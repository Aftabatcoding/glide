import AppKit
import GlideCore

final class AppDelegate: NSObject, NSApplicationDelegate {

    private let engine = ScrollEngine()
    private var config: Config = .default
    private var tap: EventTap?
    private var menu: StatusMenuController?
    private var settingsWindow: SettingsWindow?
    private var permissionTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        ConfigLoader.writeSampleIfMissing()
        config = ConfigLoader.load()

        let tap = EventTap(engine: engine, config: config)
        self.tap = tap

        menu = StatusMenuController(
            onOpenSettings: { [weak self] in self?.openSettings() },
            onOpenAccessibility: { Permissions.openAccessibilitySettings() },
            onQuit: { NSApp.terminate(nil) }
        )

        startIfPermitted()
        // The user can grant Accessibility while Glide is already running, so poll
        // cheaply until the tap comes up, then stop polling.
        permissionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.startIfPermitted()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        permissionTimer?.invalidate()
        tap?.stop()
    }

    // MARK: Settings

    private func openSettings() {
        if settingsWindow == nil {
            let window = SettingsWindow(config: config) { [weak self] updated in
                self?.handleConfigChange(updated)
            }
            settingsWindow = window
        } else {
            settingsWindow?.loadConfig(config)
        }

        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.center()
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    /// Called by the settings panel on every edit: persist, then apply live to
    /// the running tap so feel changes take effect without a relaunch.
    private func handleConfigChange(_ updated: Config) {
        config = updated
        ConfigLoader.save(updated)
        tap?.apply(updated)
    }

    // MARK: Permission polling

    private func startIfPermitted() {
        guard tap?.isRunning == false else {
            permissionTimer?.invalidate()
            permissionTimer = nil
            return
        }

        if Permissions.isAccessibilityGranted {
            let running = tap?.start() ?? false
            menu?.setStatus(running ? .active : .failed)
        } else {
            menu?.setStatus(.needsPermission)
        }
    }
}
