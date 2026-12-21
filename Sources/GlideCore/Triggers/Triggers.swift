import Foundation

/// A 2D point in screen coordinates. Kept as a plain struct so `GlideCore`
/// stays free of CoreGraphics and remains portable to the Windows core.
public struct Point: Equatable, Sendable, Codable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public static let zero = Point(x: 0, y: 0)

    public func distance(to other: Point) -> Double {
        let dx = other.x - x
        let dy = other.y - y
        return (dx * dx + dy * dy).squareRoot()
    }
}

public enum MouseButton: Int, Codable, Sendable, CaseIterable {
    case left = 0
    case right = 1
    case middle = 2
    case back = 3
    case forward = 4

    /// Human-readable name used in config files so people can hand-edit JSON.
    public var name: String {
        switch self {
        case .left: return "left"
        case .right: return "right"
        case .middle: return "middle"
        case .back: return "back"
        case .forward: return "forward"
        }
    }

    public init?(name: String) {
        switch name.lowercased() {
        case "left": self = .left
        case "right": self = .right
        case "middle": self = .middle
        case "back": self = .back
        case "forward": self = .forward
        default: return nil
        }
    }

    /// Decodes either the string name ("middle") or the raw CG button number (2).
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let name = try? container.decode(String.self), let button = MouseButton(name: name) {
            self = button
            return
        }
        let raw = try container.decode(Int.self)
        guard let button = MouseButton(rawValue: raw) else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown mouse button: \(raw)"
            )
        }
        self = button
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(name)
    }
}

public struct ModifierFlags: OptionSet, Codable, Sendable, Hashable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static let shift   = ModifierFlags(rawValue: 1 << 0)
    public static let control = ModifierFlags(rawValue: 1 << 1)
    public static let option  = ModifierFlags(rawValue: 1 << 2)
    public static let command = ModifierFlags(rawValue: 1 << 3)
}

public enum Direction: String, Codable, Sendable {
    case up, down, left, right
}

/// A single normalised input event as the trigger state machine sees it.
public struct ButtonEvent: Equatable, Sendable {
    public var button: MouseButton
    public var isDown: Bool
    public var location: Point
    public var modifiers: ModifierFlags
    public var timestamp: TimeInterval

    public init(
        button: MouseButton,
        isDown: Bool,
        location: Point = .zero,
        modifiers: ModifierFlags = [],
        timestamp: TimeInterval
    ) {
        self.button = button
        self.isDown = isDown
        self.location = location
        self.modifiers = modifiers
        self.timestamp = timestamp
    }
}

/// Context the state machine attaches to every action it fires.
public struct TriggerContext: Equatable, Sendable {
    public var bundleID: String
    public var deviceID: DeviceID?
    public var heldButtons: Set<MouseButton>

    public init(bundleID: String, deviceID: DeviceID? = nil, heldButtons: Set<MouseButton> = []) {
        self.bundleID = bundleID
        self.deviceID = deviceID
        self.heldButtons = heldButtons
    }
}

/// What the platform layer must do when the state machine fires.
public protocol TriggerSink: AnyObject {
    /// Perform an action.
    func fire(_ action: ActionID, context: TriggerContext)
    /// Synthesise a left-button drag beginning at the current cursor location.
    func beginDrag()
    /// End the synthesised drag.
    func endDrag()
}
