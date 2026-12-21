import CoreGraphics
import Foundation
import GlideCore

/// Owns the CGEvent tap and the display-frame clock that drives the scroll engine.
///
/// Threading: both the tap run-loop source and the frame timer run on the main
/// run loop, so `ScrollEngine` is touched from exactly one thread.
final class EventTap {

    /// Marker written into synthetic events so the tap ignores its own output.
    /// Without this, emitted scroll events would re-enter the tap and loop forever.
    static let syntheticMarker: Int64 = 0x474C4944_4500 // "GLIDE\0"

    private let engine: ScrollEngine
    private var port: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var frameClock: FrameClock?

    private(set) var lastError: String?

    init(engine: ScrollEngine) {
        self.engine = engine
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
            (1 << CGEventType.otherMouseDown.rawValue) |
            (1 << CGEventType.otherMouseUp.rawValue) |
            (1 << CGEventType.otherMouseDragged.rawValue)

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

        // The frame clock runs on the main queue so it shares one thread with the tap.
        let clock = FrameClock { [weak self] in self?.emitFrame() }
        clock.start()
        self.frameClock = clock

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
        switch type {

        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            // The system disabled us (callback too slow, or user input while a
            // modal was up). Re-enable immediately and never swallow this event.
            if let port = port {
                CGEvent.tapEnable(tap: port, enable: true)
            }
            return Unmanaged.passUnretained(event)

        case .scrollWheel:
            // Ignore events we synthesised ourselves.
            if event.getIntegerValueField(.eventSourceUserData) == Self.syntheticMarker {
                return Unmanaged.passUnretained(event)
            }

            let sample = makeSample(from: event)
            return engine.ingest(sample) ? nil : Unmanaged.passUnretained(event)

        default:
            return Unmanaged.passUnretained(event)
        }
    }

    // MARK: Input normalisation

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

    // MARK: Output

    private func emitFrame() {
        guard let frame = engine.tick() else { return }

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

        // Mark as synthetic before posting so our own tap can skip it.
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
