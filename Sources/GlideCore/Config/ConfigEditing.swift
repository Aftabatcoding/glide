import Foundation

// MARK: - Config editing (pure, testable)

public extension Config {

    /// The global feel with defaults applied and values clamped.
    var effectiveGlobalFeel: Feel {
        (global.feel ?? .default).sanitized()
    }

    /// Returns the profile with the given id, or nil for the global/default scope.
    func profile(id: UUID?) -> Profile? {
        guard let id else { return nil }
        return profiles.first { $0.id == id }
    }

    /// First app-specific profile that lists this bundle id.
    func profile(matchingBundleID bundleID: String) -> Profile? {
        profiles.first { $0.app.bundleIDs.contains(bundleID) }
    }

    /// Effective feel for an edit scope: a profile (falling back to the global
    /// feel when the profile has no feel of its own), or the global feel when
    /// `id` is nil.
    func feel(forProfileID id: UUID?) -> Feel {
        guard let profile = profile(id: id), let feel = profile.feel else {
            return effectiveGlobalFeel
        }
        return feel.sanitized()
    }

    /// Overwrites the feel of the global profile (`id == nil`) or of one app
    /// profile. Values are always sanitised before being stored.
    mutating func setFeel(_ feel: Feel, forProfileID id: UUID?) {
        let sanitized = feel.sanitized()
        if let id, let index = profiles.firstIndex(where: { $0.id == id }) {
            profiles[index].feel = sanitized
        } else {
            global.feel = sanitized
        }
    }

    /// Appends an app profile and returns its id.
    @discardableResult
    mutating func addProfile(name: String, bundleIDs: [String], feel: Feel? = nil) -> UUID {
        let profile = Profile(
            name: name,
            app: AppMatch(bundleIDs: bundleIDs),
            feel: feel?.sanitized()
        )
        profiles.append(profile)
        return profile.id
    }

    /// Removes an app profile. Removing an unknown id is a no-op.
    mutating func removeProfile(id: UUID) {
        profiles.removeAll { $0.id == id }
    }
}

// MARK: - Guided calibration

/// Direction of a manual calibration nudge for one feel dimension.
public enum CalibrationAdjustment: Equatable, Sendable {
    case decrease
    case keep
    case increase
}

/// User answers to the four calibration questions. Every dimension defaults to
/// `.keep`, so an empty answer set is a no-op.
public struct CalibrationAnswers: Equatable, Sendable {
    public var speed: CalibrationAdjustment
    public var inertia: CalibrationAdjustment
    public var response: CalibrationAdjustment
    public var acceleration: CalibrationAdjustment

    public init(
        speed: CalibrationAdjustment = .keep,
        inertia: CalibrationAdjustment = .keep,
        response: CalibrationAdjustment = .keep,
        acceleration: CalibrationAdjustment = .keep
    ) {
        self.speed = speed
        self.inertia = inertia
        self.response = response
        self.acceleration = acceleration
    }
}

/// Turns the calibration questions into a new `Feel`.
///
/// Speed is adjusted multiplicatively so a nudge stays proportional to the
/// current value. Inertia, response and acceleration are 0...1 perception
/// knobs and move by a fixed step. Everything is clamped via `sanitized()`.
public enum CalibrationAdvisor {

    public static let speedDownFactor = 0.8
    public static let speedUpFactor = 1.25
    public static let unitStep = 0.15

    public static func apply(_ answers: CalibrationAnswers, to feel: Feel) -> Feel {
        var result = feel.sanitized()
        result.speed = scale(result.speed, by: answers.speed)
        result.inertia = step(result.inertia, by: answers.inertia)
        result.response = step(result.response, by: answers.response)
        result.acceleration = step(result.acceleration, by: answers.acceleration)
        return result.sanitized()
    }

    private static func scale(_ value: Double, by adjustment: CalibrationAdjustment) -> Double {
        switch adjustment {
        case .decrease: return value * speedDownFactor
        case .keep: return value
        case .increase: return value * speedUpFactor
        }
    }

    private static func step(_ value: Double, by adjustment: CalibrationAdjustment) -> Double {
        switch adjustment {
        case .decrease: return value - unitStep
        case .keep: return value
        case .increase: return value + unitStep
        }
    }
}
