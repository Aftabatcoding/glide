import Foundation

/// A declarative action. Kept as a flat struct so it round-trips through JSON
/// without custom coding keys and so new action kinds are additive.
public struct ActionID: Codable, Hashable, Sendable {
    public enum Kind: String, Codable, Sendable, CaseIterable {
        case none
        case keystroke
        case mediaKey
        case openApp
        case openURL
        case systemAction
        case windowSnap
        case runShortcut
        case macro
        case shell
    }

    public var kind: Kind
    /// Kind-specific payload. `keystroke` uses "cmd+shift+t", `openApp` a bundle id,
    /// `systemAction` a documented name such as "missionControl".
    public var payload: String

    public init(kind: Kind, payload: String = "") {
        self.kind = kind
        self.payload = payload
    }

    public static let none = ActionID(kind: .none)

    public static func keystroke(_ value: String) -> ActionID {
        ActionID(kind: .keystroke, payload: value)
    }

    public static func systemAction(_ value: String) -> ActionID {
        ActionID(kind: .systemAction, payload: value)
    }
}

/// When a binding fires.
public enum TriggerKind: String, Codable, Sendable, CaseIterable {
    case click
    case doubleClick
    case longPress
    case clickDrag
    case holdMoveUp
    case holdMoveDown
    case holdMoveLeft
    case holdMoveRight
}

public struct Binding: Codable, Hashable, Sendable, Identifiable {
    public var id: UUID
    public var button: MouseButton
    public var trigger: TriggerKind
    public var action: ActionID

    public init(id: UUID = UUID(), button: MouseButton, trigger: TriggerKind, action: ActionID) {
        self.id = id
        self.button = button
        self.trigger = trigger
        self.action = action
    }
}
