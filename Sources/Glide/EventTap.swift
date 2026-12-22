import AppKit
import CoreGraphics
import Foundation
import GlideCore

/// Owns the CGEvent tap, the display-link frame clock, the trigger machine and
/// the action executor.
///
/// Threading: the tap run-loop source, the frame tick and every mutation of
/// `ScrollEngine` / `TriggerFSM` happen on the main thread. The display link only
/// signals the main queue.
final class EventTap {

    /// Marker written into every synthetic event so the tap ignores its own output.
    /// Without this, emitted scroll/mouse/key events would re-enter the tap and loop.
    static let syntheticMarker: Int64 = 0x474C4944_4500 // "GLIDE\0"

    private let engine: ScrollEngine
    private let fsm: TriggerFSM
    private let executor: ActionExecutor
    private var resolver: ProfileResolver
    private let clock: Clock

    private var port: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var frameClock: FrameClock?

    private var lastBundleID = ""
    private var profileCheckCountdown = 0

    private(set) var lastError: String?

    init(engine: ScrollEngine, config: Config, clock: Clock = SystemClock()) {
        let executor = ActionExecutor()
        self.engine = engine
        self.clock = clock
        self.executor = executor
        self.resolver = ProfileResolver(config: config)
        self.fsm = TriggerFSM(bindings: config.global.bindings, sink: executor, clock: clock)
        self.engine.feel = config.global.feel ?? .default
    }

    deinit {
        stop()
    }

    var isRunning: Bool {
        port != nil
    }

    // MARK: Lifecycle

    @discardableResult
    func start() -> Bool {
        guard port == nil else { return true }

        let mask: CGEventMask =
            (1 << CGEventType.scrollWheel.rawValue) |
            (1 << CGEventType.leftMouseDown.rawValue) |
            (1 << CGEventType.leftMouseUp.rawValue) |
            (1 << CGEventType.rightMouseDown.rawValue) |
            (1 << CGEventType.rightMouseUp.rawValue) |
            (1 << CGEventType.otherMouseDown.rawValue) |
            (1 << CGEventType.otherMouseUp.rawValue)

        let userInfo = Unmanaged.passUnretained(self).toOpaque()

        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: glideTapCallback,
            userInfo: userInfo
        ) else {
            lastError = "CGEvent.tapCreate returned nil (Accessibility not granted?)"
            return false
        }

        self.port = port

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0)
        self.runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)

        let frameClock = FrameClock { [weak self] in self?.frameTick() }
        frameClock.start()
        self.frameClock = frameClock

        lastError = nil
        return true
    }

    func stop() {
        frameClock?.stop()
        frameClock = nil

        if let port = port {
            CGEvent.tapEnable(tap: port, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        port = nil
        runLoopSource = nil
    }

    // MARK: Tap callback

    fileprivate func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        // Never process our own synthetic output.
        if event.getIntegerValueField(.eventSourceUserData) == Self.syntheticMarker {
            return Unmanaged.passUnretained(event)
        }

        switch type {

        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            // The system disabled us (callback too slow, or user input while a
            // modal was up). Re-enable immediately and never swallow this event.
            if let port = port {
                CGEvent.tapEnable(tap: port, enable: true)
            }
            return Unmanaged.passUnretained(event)

        case .scrollWheel:
            let sample = makeSample(from: event)
            let swallowed = engine.ingest(sample)
            if swallowed {
                frameClock?.setActive(true)
            }
            return swallowed ? nil : Unmanaged.passUnretained(event)

        case .leftMouseDown, .leftMouseUp,
             .rightMouseDown, .rightMouseUp,
             .otherMouseDown, .otherMouseUp:
            return handleButton(type: type, event: event)

        default:
            return Unmanaged.passUnretained(event)
        }
    }

    // MARK: Button handling

    private func handleButton(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        refreshProfileIfNeeded()

        let rawButton = Int(event.getIntegerValueField(.mouseEventButtonNumber))
        let button = MouseButton(rawValue: rawButton) ?? .middle

        let isDown: Bool
        switch type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            isDown = true
        default:
            isDown = false
        }

        let location = event.location
        let buttonEvent = ButtonEvent(
            button: button,
            isDown: isDown,
            location: Point(x: Double(location.x), y: Double(location.y)),
            modifiers: modifiers(from: event.flags),
            timestamp: ProcessInfo.processInfo.systemUptime
        )

        let swallowed = fsm.handle(buttonEvent, context: makeContext())

        // Keep the frame clock alive while a button is held so hold-and-move
        // gestures and drag synthesis are detected by pointer polling.
        if swallowed || isDown {
            frameClock?.setActive(true)
        }

        return swallowed ? nil : Unmanaged.passUnretained(event)
    }

    private func modifiers(from flags: CGEventFlags) -> ModifierFlags {
        var result: ModifierFlags = []
        if flags.contains(.maskShift) { result.insert(.shift) }
        if flags.contains(.maskControl) { result.insert(.control) }
        if flags.contains(.maskAlternate) { result.insert(.option) }
        if flags.contains(.maskCommand) { result.insert(.command) }
        return result
    }

    // MARK: Profile refresh

    /// Applies an edited configuration while running: replaces the profile
    /// resolver and immediately re-resolves the active app's feel + bindings.
    func apply(_ config: Config) {
        resolver = ProfileResolver(config: config)
        refreshProfileIfNeeded(force: true)
    }

    private func refreshProfileIfNeeded(force: Bool = false) {
        let bundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? ""
        if !force && bundleID == lastBundleID { return }
        lastBundleID = bundleID

        let profile = resolver.resolve(bundleID: bundleID, device: nil)
        fsm.bindings = profile.bindings
        if let feel = profile.feel {
            engine.feel = feel
        }
    }

    private func makeContext() -> TriggerContext {
        TriggerContext(
            bundleID: lastBundleID,
            deviceID: nil,
            heldButtons: fsm.heldButtons
        )
    }

    // MARK: Frame tick

    private func frameTick() {
        if let frame = engine.tick() {
            emitScroll(frame)
        }

        // Re-resolve the frontmost app about twice a second instead of every frame.
        profileCheckCountdown -= 1
        if profileCheckCountdown <= 0 {
            profileCheckCountdown = 30
            refreshProfileIfNeeded()
        }

        // Pointer polling drives hold-and-move gestures and drag detection.
        if !fsm.heldButtons.isEmpty {
            let location = CGEvent(source: nil)?.location ?? .zero
            fsm.handleMove(
                to: Point(x: Double(location.x), y: Double(location.y)),
                context: makeContext()
            )
        }

        executor.updateDrag()

        let active = !engine.isIdle || !fsm.heldButtons.isEmpty || executor.isDragging
        frameClock?.setActive(active)
    }

    // MARK: Scroll input

    private func makeSample(from event: CGEvent) -> ScrollSample {
        let isContinuous = event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0
        let pointDelta = event.getDoubleValueField(.scrollWheelEventPointDeltaAxis1)
        let lineDelta = event.getDoubleValueField(.scrollWheelEventDeltaAxis1)

        // Mice report line deltas; trackpads report pixel deltas. Convert lines to
        // points here so the engine only ever thinks in points.
        let axis1: Double
        if isContinuous {
            axis1 = pointDelta
        } else if lineDelta != 0 {
            axis1 = lineDelta * engine.feel.pixelsPerLine
        } else {
            axis1 = pointDelta
        }

        let rawPhase = Int(event.getIntegerValueField(.scrollWheelEventScrollPhase))
        let phase = ScrollPhase(rawValue: rawPhase) ?? .none

        return ScrollSample(
            axis1: axis1,
            axis2: 0,
            timestamp: ProcessInfo.processInfo.systemUptime,
            isContinuous: isContinuous,
            phase: phase
        )
    }

    private func emitScroll(_ frame: ScrollFrame) {
        guard let event = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .pixel,
            wheelCount: 1,
            wheel1: frame.axis1,
            wheel2: 0,
            wheel3: 0
        ) else {
            return
        }

        event.setIntegerValueField(.eventSourceUserData, value: Self.syntheticMarker)
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: 1)
        event.setIntegerValueField(.scrollWheelEventScrollPhase, value: Int64(frame.phase.rawValue))

        event.post(tap: .cghidEventTap)
    }
}

// MARK: - C callback

private func glideTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else {
        return Unmanaged.passUnretained(event)
    }
    let tap = Unmanaged<EventTap>.fromOpaque(userInfo).takeUnretainedValue()
    return tap.handle(type: type, event: event)
}
