import Foundation

/// The scroll engine.
///
/// Turns discrete, line-based wheel ticks into a continuous, pixel-accurate,
/// phase-tagged stream emitted at most once per display frame.
///
/// Usage from the platform layer:
/// ```
/// // inside the event tap, for every scroll event:
/// let swallow = engine.ingest(sample)
/// if swallow { return nil }              // suppress the original event
///
/// // on every display frame:
/// if let frame = engine.tick() { emit(frame) }
/// ```
///
/// The engine holds no platform types and never touches the clock except through
/// the injected `Clock`, so a recorded trace replays identically in tests.
public final class ScrollEngine {

    // MARK: Configuration

    public var feel: Feel {
        didSet {
            let sanitized = feel.sanitized()
            if sanitized != feel { feel = sanitized; return }
            spring.stiffness = feel.springStiffness
            spring.damping = feel.springDamping
        }
    }

    /// Whether input that already reports continuous deltas (trackpad, Magic Mouse)
    /// should be transformed. Off by default so Apple devices pass through untouched.
    public var transformContinuousInput: Bool = false

    // MARK: State

    private var spring: Spring
    private let clock: Clock
    private let frameInterval: TimeInterval

    /// Integer points handed to the emitter so far. `spring.position - emittedPosition`
    /// is the un-emitted remainder; because `emittedPosition` is integer-exact, that
    /// difference already carries the fractional part, so no separate accumulator is kept.
    private var emittedPosition: Double = 0

    private var lastTickAt: TimeInterval
    private var lastInputAt: TimeInterval
    private var hasEmittedInGesture = false
    private var gestureDidStart = false

    // MARK: Init

    public init(feel: Feel = .default, clock: Clock = SystemClock(), frameInterval: TimeInterval = 1.0 / 120.0) {
        let sanitized = feel.sanitized()
        self.feel = sanitized
        self.clock = clock
        self.frameInterval = frameInterval
        self.spring = Spring(
            stiffness: sanitized.springStiffness,
            damping: sanitized.springDamping
        )
        self.lastTickAt = clock.now
        self.lastInputAt = clock.now
    }

    // MARK: Input

    /// Feed one input tick. Returns `true` when the caller must swallow the
    /// original event, `false` when it should be passed through untouched.
    @discardableResult
    public func ingest(_ sample: ScrollSample) -> Bool {
        if sample.isContinuous && !transformContinuousInput {
            return false
        }
        guard sample.axis1 != 0 || sample.axis2 != 0 else {
            return false
        }
        // Ignore the tail of a gesture we did not originate.
        if sample.phase == .ended || sample.phase == .cancelled || sample.phase == .momentumEnded {
            return false
        }

        let delta = sample.axis1 * feel.speed * feel.direction.sign * accelerationGain()
        let now = clock.now
        let gap = now - lastInputAt
        lastInputAt = now

        // A pause longer than 250 ms starts a new gesture even if no `ended`
        // event arrived (some devices never send one).
        if gap > 0.25 && spring.isSettled {
            resetGestureState()
        }

        if feel.stopOnReverse && spring.velocity * delta < 0 {
            // Hard stop at the current position, then start moving the other way.
            spring.halt(at: spring.position)
            emittedPosition = spring.position
        }

        spring.target += delta
        gestureDidStart = true
        return true
    }

    /// Multiplier applied to fast input so a flick travels further than a slow drag.
    /// Bounded so a pathological velocity cannot produce a runaway jump.
    private func accelerationGain() -> Double {
        guard feel.acceleration > 0 else { return 1.0 }
        let reference: Double = 1200.0
        let ratio = min(abs(spring.velocity) / reference, 1.5)
        return 1.0 + feel.acceleration * ratio
    }

    // MARK: Output

    /// Advance the animation and produce at most one frame.
    /// Call exactly once per display frame.
    public func tick() -> ScrollFrame? {
        let now = clock.now
        var dt = now - lastTickAt
        lastTickAt = now
        if dt <= 0 { dt = frameInterval }
        dt = min(dt, 0.05)

        if spring.isSettled {
            guard hasEmittedInGesture else {
                // Nothing moved enough to emit: release the gesture flag so the
                // frame clock can park instead of running at 120 Hz forever.
                gestureDidStart = false
                return nil
            }
            // Emit the closing frame of the gesture.
            hasEmittedInGesture = false
            gestureDidStart = false
            // Snap the spring to its target, but keep `emittedPosition` integer so the
            // sub-pixel remainder carries into the next gesture instead of being lost.
            spring.halt(at: spring.target)
            return ScrollFrame(axis1: 0, axis2: 0, phase: .ended)
        }

        // Fixed sub-steps keep the trajectory frame-rate independent.
        let steps = max(1, Int((dt / frameInterval).rounded()))
        let h = dt / Double(steps)
        for _ in 0..<steps {
            spring.step(dt: h)
        }

        let raw = spring.position - emittedPosition
        let intDelta = raw.rounded(.towardZero)

        guard intDelta != 0 else {
            return nil
        }
        emittedPosition += intDelta

        let phase: ScrollPhase = hasEmittedInGesture ? .changed : .began
        hasEmittedInGesture = true
        return ScrollFrame(axis1: Int32(intDelta), axis2: 0, phase: phase)
    }

    // MARK: State

    /// True when nothing is moving and nothing is pending. The platform layer uses
    /// this to park the frame clock instead of burning CPU at 120 Hz forever.
    public var isIdle: Bool {
        spring.isSettled && !hasEmittedInGesture && !gestureDidStart
    }

    /// Cancel the current gesture and emit a cancelled phase if one was in flight.
    public func cancel() -> ScrollFrame? {
        let wasActive = hasEmittedInGesture
        resetGestureState()
        return wasActive ? ScrollFrame(axis1: 0, axis2: 0, phase: .cancelled) : nil
    }

    /// Full reset, e.g. when the event tap is rebuilt after a permission change.
    public func reset() {
        spring.reset()
        emittedPosition = 0
        lastTickAt = clock.now
        lastInputAt = clock.now
        resetGestureState()
    }

    private func resetGestureState() {
        hasEmittedInGesture = false
        gestureDidStart = false
    }
}
