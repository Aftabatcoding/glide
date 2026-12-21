import AppKit

// Single-process design for v1:
// the status-bar agent and the settings UI live in one bundle so the user grants
// Accessibility exactly once. See RELEASE.md for why we did not split it.
let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.setActivationPolicy(.accessory)
application.run()
