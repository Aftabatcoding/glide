import Foundation

/// Phase of a scroll gesture, mirroring CoreGraphics' `kCGScrollPhase*` values.
public enum ScrollPhase: Int, Codable, Sendable {
    case none = 0
    case began = 1
    case changed = 2
    case ended = 4
    case cancelled = 8
    case momentumBegan = 16
    case momentumChanged = 32
    case momentumEnded = 64
}

/// Direction convention.
/// - `traditional`: wheel forward scrolls the content down (classic desktop behaviour).
/// - `natural`: wheel forward scrolls the content up (touch/trackpad behaviour).
public enum ScrollDirection: String, Codable, Sendable {
    case traditional
    case natural

    /// Sign applied to raw input deltas.
    public var sign: Double {
        self == .natural ? -1.0 : 1.0
    }
}

/// One normalised input tick, already converted to points.
///
/// The app layer is responsible for turning line-based wheel deltas into points
/// (`lines * pixelsPerLine`) before handing the sample to the engine, so the
/// engine itself stays free of platform knowledge.
public struct ScrollSample: Sendable, Equatable {
    /// Vertical delta in points. Positive = content moves down.
    public var axis1: Double
    /// Horizontal delta in points. Positive = content moves right.
    public var axis2: Double
    public var timestamp: TimeInterval
    /// True when the source device already produces trackpad-grade continuous deltas.
    public var isContinuous: Bool
    public var phase: ScrollPhase

    public init(
        axis1: Double,
        axis2: Double = 0,
        timestamp: TimeInterval,
        isContinuous: Bool = false,
        phase: ScrollPhase = .none
    ) {
        self.axis1 = axis1
        self.axis2 = axis2
        self.timestamp = timestamp
        self.isContinuous = isContinuous
        self.phase = phase
    }
}

/// One frame to emit. At most one per display frame.
public struct ScrollFrame: Sendable, Equatable {
    public var axis1: Int32
    public var axis2: Int32
    public var phase: ScrollPhase

    public init(axis1: Int32, axis2: Int32 = 0, phase: ScrollPhase) {
        self.axis1 = axis1
        self.axis2 = axis2
        self.phase = phase
    }
}

/// User-facing feel. Deliberately expressed as perception, not physics.
///
/// `inertia` and `response` are 0...1 and are mapped to spring parameters
/// internally, so a UI slider never exposes a stiffness constant to a user.
public struct Feel: Codable, Sendable, Equatable, Hashable {
    /// Global multiplier on distance travelled. 1.0 = calibrated baseline.
    public var speed: Double
    /// 0...1. How much a fast flick outruns a slow drag.
    public var acceleration: Double
    /// 0...1. How long the content keeps gliding after input stops.
    public var inertia: Double
    /// 0...1. How quickly the glide resolves. Higher = snappier, lower = floatier.
    public var response: Double
    public var direction: ScrollDirection
    /// Points per wheel line for devices that only report line deltas.
    public var pixelsPerLine: Double
    /// Kill velocity the moment the user reverses direction.
    public var stopOnReverse: Bool
    /// Emit momentum-phase events in addition to scroll phases.
    /// Off by default: apps that render their own momentum double-scroll if this is on.
    public var emitMomentumPhase: Bool

    public init(
        speed: Double = 1.0,
        acceleration: Double = 0.5,
        inertia: Double = 0.55,
        response: Double = 0.6,
        direction: ScrollDirection = .traditional,
        pixelsPerLine: Double = 40,
        stopOnReverse: Bool = true,
        emitMomentumPhase: Bool = false
    ) {
        self.speed = speed
        self.acceleration = acceleration
        self.inertia = inertia
        self.response = response
        self.direction = direction
        self.pixelsPerLine = pixelsPerLine
        self.stopOnReverse = stopOnReverse
        self.emitMomentumPhase = emitMomentumPhase
    }

    public static let `default` = Feel()

    /// Spring stiffness derived from `inertia` and `response`.
    /// Low inertia + high response = tight, snappy. High inertia + low response = long, floaty glide.
    public var springStiffness: Double {
        let base = 300.0 - 240.0 * clamp(inertia)
        let responsiveness = 0.4 + 1.6 * clamp(response)
        return max(20.0, base * responsiveness)
    }

    /// Critical damping for the derived stiffness: no overshoot, no oscillation.
    public var springDamping: Double {
        2.0 * (springStiffness).squareRoot()
    }

    /// Clamp all fields into their valid range. Called on load so a hand-edited
    /// JSON config can never produce a runaway spring.
    public func sanitized() -> Feel {
        var f = self
        f.speed = clamp(f.speed, 0.1, 5.0)
        f.acceleration = clamp(f.acceleration)
        f.inertia = clamp(f.inertia)
        f.response = clamp(f.response)
        f.pixelsPerLine = min(max(f.pixelsPerLine, 1.0), 400.0)
        return f
    }

    private func clamp(_ value: Double, _ lower: Double = 0, _ upper: Double = 1) -> Double {
        min(max(value, lower), upper)
    }
}
