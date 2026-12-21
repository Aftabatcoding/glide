import AppKit
import ApplicationServices

enum GlidePermission {
    case active
    case needsPermission
    case failed
}

enum Permissions {

    /// True when this process is trusted for Accessibility, which is what a
    /// session-level event tap needs in order to both observe and modify events.
    static var isAccessibilityGranted: Bool {
        AXIsProcessTrusted()
    }

    /// Ask macOS to show its Accessibility prompt. Returns the current state.
    @discardableResult
    static func requestAccessibility() -> Bool {
        let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [promptKey: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    /// Open the exact Security & Privacy pane for Accessibility.
    static func openAccessibilitySettings() {
        guard let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        ) else {
            return
        }
        NSWorkspace.shared.open(url)
    }
}
