import AppKit
import GlideCore

final class AppDelegate: NSObject, NSApplicationDelegate {

    private let engine = ScrollEngine()
    private var tap: EventTap?
    private var menu: StatusMenuController?
    private var permissionTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        ConfigLoader.writeSampleIfMissing()
        let config = ConfigLoader.load()

        let tap = EventTap(engine: engine, config: config)
        self.tap = tap

        menu = StatusMenuController(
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
