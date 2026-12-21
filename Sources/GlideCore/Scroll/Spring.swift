import Foundation

/// A one-dimensional, critically-damped spring.
///
/// Integrates with semi-implicit Euler in fixed sub-steps. Deterministic: the same
/// inputs always produce the same trajectory, which is what makes golden-trace
/// tests for the scroll engine possible.
public struct Spring: Sendable, Equatable {
    /// Current position, in points.
    public var position: Double
    /// Current velocity, in points per second.
    public var velocity: Double
    /// Where the spring is heading.
    public var target: Double

    public var stiffness: Double
    public var damping: Double

    /// Below these thresholds the spring is considered at rest.
    public var positionTolerance: Double
    public var velocityTolerance: Double

    public init(
        stiffness: Double,
        damping: Double,
        position: Double = 0,
        velocity: Double = 0,
        target: Double = 0,
        positionTolerance: Double = 0.05,
        velocityTolerance: Double = 0.5
    ) {
        self.stiffness = stiffness
        self.damping = damping
        self.position = position
        self.velocity = velocity
        self.target = target
        self.positionTolerance = positionTolerance
        self.velocityTolerance = velocityTolerance
    }

    /// Advance by `dt` seconds. `dt` is clamped to 50 ms so a stall (sleep/wake,
    /// debugger break) can never produce a multi-hundred-point jump.
    public mutating func step(dt: Double) {
        let h = min(max(dt, 0), 0.05)
        guard h > 0 else { return }
        let accel = -stiffness * (position - target) - damping * velocity
        velocity += accel * h
        position += velocity * h
    }

    public var isSettled: Bool {
        abs(position - target) < positionTolerance && abs(velocity) < velocityTolerance
    }

    /// Stop dead and snap to the target. Used on direction reversal and on reset.
    public mutating func halt(at newPosition: Double? = nil) {
        if let newPosition {
            self.position = newPosition
            self.target = newPosition
        } else {
            self.target = self.position
        }
        self.velocity = 0
    }

    public mutating func reset() {
        position = 0
        velocity = 0
        target = 0
    }
}
