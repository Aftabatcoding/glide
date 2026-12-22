import AppKit

/// The menu-bar item. This is the only UI in M0: it shows status, explains why
/// Glide needs Accessibility, and offers a way to quit.
final class StatusMenuController: NSObject {

    private let statusItem: NSStatusItem
    private let onOpenSettings: () -> Void
    private let onOpenAccessibility: () -> Void
    private let onQuit: () -> Void

    private let statusMenuItem = NSMenuItem(title: "Starting…", action: nil, keyEquivalent: "")
    private let grantItem = NSMenuItem(
        title: "Grant Accessibility Access…",
        action: #selector(openAccessibility(_:)),
        keyEquivalent: ""
    )

    init(
        onOpenSettings: @escaping () -> Void,
        onOpenAccessibility: @escaping () -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.onOpenSettings = onOpenSettings
        self.onOpenAccessibility = onOpenAccessibility
        self.onQuit = onQuit
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        let menu = NSMenu()
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)
        menu.addItem(.separator())

        let settingsItem = NSMenuItem(
            title: "Settings…",
            action: #selector(openSettings(_:)),
            keyEquivalent: ","
        )
        settingsItem.target = self
        menu.addItem(settingsItem)

        grantItem.target = self
        menu.addItem(grantItem)
        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit Glide", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        statusItem.button?.title = "Glide"
    }

    func setStatus(_ status: GlidePermission) {
        switch status {
        case .active:
            statusItem.button?.title = "Glide ●"
            statusMenuItem.title = "Glide is active"
            grantItem.isHidden = true
        case .needsPermission:
            statusItem.button?.title = "Glide ○"
            statusMenuItem.title = "Accessibility access is required"
            grantItem.isHidden = false
        case .failed:
            statusItem.button?.title = "Glide ✕"
            statusMenuItem.title = "Could not start the input tap"
            grantItem.isHidden = false
        }
    }

    @objc private func openSettings(_ sender: Any?) {
        onOpenSettings()
    }

    @objc private func openAccessibility(_ sender: Any?) {
        onOpenAccessibility()
    }

    @objc private func quit() {
        onQuit()
    }
}
