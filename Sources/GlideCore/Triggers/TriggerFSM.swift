import Foundation

/// Turns raw button events into trigger decisions.
///
/// The machine never performs side effects itself: it reports decisions through
/// `TriggerSink`. That keeps every gesture rule testable headlessly and keeps the
/// event-tap callback free of business logic.
public final class TriggerFSM {

    // MARK: Configuration

    public var bindings: [Binding] {
        didSet { rebuildIndex() }
    }

    /// Held longer than this fires `longPress` instead of `click`.
    public var longPressThreshold: TimeInterval = 0.35
    /// Two clicks within this window fire `doubleClick` in addition to `click`.
    public var doubleClickWindow: TimeInterval = 0.25
    /// Movement past this distance (points) starts a synthetic drag.
    public var dragThreshold: Double = 4.0
    /// Movement past this distance (points) fires a directional hold-move action.
    public var moveThreshold: Double = 24.0
    /// A button held for a directional action is suppressed for this long after firing.
    public var postFireCooldown: TimeInterval = 0.2

    // MARK: Dependencies

    private let clock: Clock
    private weak var sink: TriggerSink?
    private var index: [MouseButton: [TriggerKind: ActionID]] = [:]

    // MARK: Per-button state

    private var downAt: [MouseButton: TimeInterval] = [:]
    private var downPoint: [MouseButton: Point] = [:]
    private var lastClickAt: [MouseButton: TimeInterval] = [:]
    private var firedDirectional: Set<MouseButton> = []
    private var dragging: MouseButton?
    private var firedAt: TimeInterval = -.greatestFiniteMagnitude

    public init(bindings: [Binding] = [], sink: TriggerSink?, clock: Clock = SystemClock()) {
        self.bindings = bindings
        self.sink = sink
        self.clock = clock
        rebuildIndex()
    }

    // MARK: Queries

    /// True when at least one binding targets this button, so the platform layer
    /// knows whether to swallow the original event.
    public func hasBindings(for button: MouseButton) -> Bool {
        index[button]?.isEmpty == false
    }

    /// Buttons currently held down.
    public var heldButtons: Set<MouseButton> {
        Set(downAt.keys)
    }

    // MARK: Input

    /// Handle a button down/up. Returns `true` when the caller must swallow the event.
    @discardableResult
    public func handle(_ event: ButtonEvent, context: TriggerContext) -> Bool {
        guard hasBindings(for: event.button) else {
            return false
        }

        var ctx = context
        ctx.heldButtons = heldButtons

        if event.isDown {
            downAt[event.button] = event.timestamp
            downPoint[event.button] = event.location
            firedDirectional.remove(event.button)
            return true
        }

        // Release path.
        guard let startedAt = downAt[event.button] else {
            return false
        }
        let held = event.timestamp - startedAt
        downAt[event.button] = nil
        downPoint[event.button] = nil

        // Finish an in-flight drag before doing anything else.
        if dragging == event.button {
            dragging = nil
            sink?.endDrag()
            firedDirectional.remove(event.button)
            return true
        }

        // A directional action already fired while held: do not also click.
        if firedDirectional.contains(event.button) {
            firedDirectional.remove(event.button)
            return true
        }

        // A directional gesture that never crossed the threshold is just a click.
        if let action = index[event.button]?[.doubleClick],
           let previous = lastClickAt[event.button],
           event.timestamp - previous <= doubleClickWindow {
            lastClickAt[event.button] = nil
            sink?.fire(action, context: ctx)
            return true
        }

        if held >= longPressThreshold, let action = index[event.button]?[.longPress] {
            lastClickAt[event.button] = nil
            sink?.fire(action, context: ctx)
            return true
        }

        lastClickAt[event.button] = event.timestamp

        if let action = index[event.button]?[.click] {
            sink?.fire(action, context: ctx)
        }
        return true
    }

    /// Handle pointer movement. Drives drag synthesis and directional hold-move.
    public func handleMove(to point: Point, context: TriggerContext) {
        guard let button = downAt.keys.first,
              let origin = downPoint[button] else {
            return
        }
        guard clock.now - firedAt >= postFireCooldown else { return }

        let moved = origin.distance(to: point)

        // Drag takes precedence once it has started.
        if dragging == button {
            return
        }

        if index[button]?[.clickDrag] != nil, moved > dragThreshold {
            dragging = button
            sink?.beginDrag()
            return
        }

        guard moved > moveThreshold,
              index[button]?[.holdMoveUp] != nil || index[button]?[.holdMoveDown] != nil
                || index[button]?[.holdMoveLeft] != nil || index[button]?[.holdMoveRight] != nil else {
            return
        }

        let dx = point.x - origin.x
        let dy = point.y - origin.y
        let kind: TriggerKind
        if abs(dx) > abs(dy) {
            kind = dx > 0 ? .holdMoveRight : .holdMoveLeft
        } else {
            kind = dy > 0 ? .holdMoveDown : .holdMoveUp
        }

        guard let action = index[button]?[kind] else { return }

        var ctx = context
        ctx.heldButtons = heldButtons
        firedDirectional.insert(button)
        firedAt = clock.now
        sink?.fire(action, context: ctx)
    }

    /// Called when the tap is disabled or the app loses focus mid-gesture.
    public func cancelAll() {
        if dragging != nil {
            sink?.endDrag()
        }
        dragging = nil
        downAt.removeAll()
        downPoint.removeAll()
        firedDirectional.removeAll()
        lastClickAt.removeAll()
    }

    // MARK: Index

    private func rebuildIndex() {
        var next: [MouseButton: [TriggerKind: ActionID]] = [:]
        for binding in bindings {
            next[binding.button, default: [:]][binding.trigger] = binding.action
        }
        index = next
    }
}
