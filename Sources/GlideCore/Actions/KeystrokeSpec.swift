import Foundation

/// A parsed keyboard shortcut such as `cmd+shift+t`.
///
/// Pure platform-independent parsing so it can be unit tested and reused by the
/// Windows port; the macOS layer maps `key` and `modifiers` to CGKeyCodes/flags.
public struct KeystrokeSpec: Equatable, Sendable {
    /// Lowercased key name, e.g. "t", "[", "up", "return".
    public var key: String
    /// Canonical modifiers in press order: cmd, ctrl, opt, shift.
    public var modifiers: [String]

    public init?(parsing raw: String) {
        let parts = raw
            .lowercased()
            .split(separator: "+", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count >= 1, let key = parts.last, !key.isEmpty else {
            return nil
        }

        var modifiers: [String] = []
        for part in parts.dropLast() {
            let canonical: String
            switch part {
            case "cmd", "command", "meta": canonical = "cmd"
            case "ctrl", "control": canonical = "ctrl"
            case "opt", "option", "alt", "altgr": canonical = "opt"
            case "shift": canonical = "shift"
            default: return nil
            }
            if !modifiers.contains(canonical) {
                modifiers.append(canonical)
            }
        }

        // Canonical order so "option+command+x" and "cmd+opt+x" are equal.
        let order = ["cmd", "ctrl", "opt", "shift"]
        modifiers.sort { (order.firstIndex(of: $0) ?? 0) < (order.firstIndex(of: $1) ?? 0) }

        self.key = key
        self.modifiers = modifiers
    }

    public var description: String {
        (modifiers + [key]).joined(separator: "+")
    }
}
