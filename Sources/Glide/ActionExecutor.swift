import AppKit
import CoreGraphics
import GlideCore

/// Performs actions on macOS and synthesises the mouse events for click-and-drag.
///
/// Every event it posts carries `EventTap.syntheticMarker` so Glide's own tap
/// ignores it.
final class ActionExecutor: TriggerSink {

    // MARK: Drag state

    private var dragging = false
    private var lastDragPoint = CGPoint.zero

    var isDragging: Bool { dragging }

    // MARK: TriggerSink

    func fire(_ action: ActionID, context: TriggerContext) {
        switch action.kind {
        case .none:
            break
        case .keystroke:
            postKeystroke(action.payload)
        case .systemAction:
            performSystemAction(action.payload)
        case .openApp:
            openApp(action.payload)
        case .openURL:
            if let url = URL(string: action.payload) {
                NSWorkspace.shared.open(url)
            }
        case .mediaKey, .windowSnap, .runShortcut, .macro, .shell:
            NSLog("Glide: action kind '\(action.kind.rawValue)' is not implemented yet")
        }
    }

    func beginDrag() {
        guard !dragging, let point = CGEvent(source: nil)?.location else { return }
        dragging = true
        lastDragPoint = point
        postMouse(.leftMouseDown, at: point)
    }

    /// Called from the frame clock while a synthesised drag is in flight.
    func updateDrag() {
        guard dragging, let point = CGEvent(source: nil)?.location else { return }
        if point != lastDragPoint {
            lastDragPoint = point
            postMouse(.leftMouseDragged, at: point)
        }
    }

    func endDrag() {
        guard dragging else { return }
        let point = CGEvent(source: nil)?.location ?? lastDragPoint
        dragging = false
        postMouse(.leftMouseUp, at: point)
    }

    // MARK: Mouse synthesis

    private func postMouse(_ type: CGEventType, at point: CGPoint) {
        guard let event = CGEvent(
            mouseEventSource: nil,
            mouseType: type,
            mouseCursorPosition: point,
            mouseButton: .left
        ) else {
            return
        }
        event.setIntegerValueField(.eventSourceUserData, value: EventTap.syntheticMarker)
        event.post(tap: .cghidEventTap)
    }

    // MARK: Keyboard synthesis

    private func postKeystroke(_ raw: String) {
        guard let spec = KeystrokeSpec(parsing: raw),
              let keyCode = Self.keyCodes[spec.key] else {
            NSLog("Glide: cannot parse keystroke '\(raw)'")
            return
        }

        var flags: CGEventFlags = []
        for modifier in spec.modifiers {
            switch modifier {
            case "cmd": flags.insert(.maskCommand)
            case "ctrl": flags.insert(.maskControl)
            case "opt": flags.insert(.maskAlternate)
            case "shift": flags.insert(.maskShift)
            default: break
            }
        }

        guard let down = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: true),
              let up = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: false) else {
            return
        }

        for event in [down, up] {
            event.flags = flags
            event.setIntegerValueField(.eventSourceUserData, value: EventTap.syntheticMarker)
            event.post(tap: .cghidEventTap)
        }
    }

    // MARK: System actions

    private func performSystemAction(_ name: String) {
        switch name {
        case "missionControl":
            postKeystroke("ctrl+up")
        case "appExpose":
            postKeystroke("ctrl+down")
        case "launchpad":
            openApp("/System/Applications/Launchpad.app")
        default:
            NSLog("Glide: unknown system action '\(name)'")
        }
    }

    private func openApp(_ target: String) {
        let workspace = NSWorkspace.shared

        if target.contains("/") {
            let url = URL(fileURLWithPath: target)
            workspace.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration(), completionHandler: nil)
            return
        }

        if let url = workspace.urlForApplication(withBundleIdentifier: target) {
            workspace.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration(), completionHandler: nil)
            return
        }

        if let url = URL(string: target) {
            workspace.open(url)
        }
    }

    // MARK: Key code table (US layout, ANSI virtual key codes)

    private static let keyCodes: [String: CGKeyCode] = [
        "a": 0x00, "s": 0x01, "d": 0x02, "f": 0x03, "h": 0x04, "g": 0x05, "z": 0x06,
        "x": 0x07, "c": 0x08, "v": 0x09, "b": 0x0B, "q": 0x0C, "w": 0x0D, "e": 0x0E,
        "r": 0x0F, "y": 0x10, "t": 0x11,
        "1": 0x12, "2": 0x13, "3": 0x14, "4": 0x15, "6": 0x16, "5": 0x17, "=": 0x18,
        "9": 0x19, "7": 0x1A, "-": 0x1B, "8": 0x1C, "0": 0x1D, "]": 0x1E, "o": 0x1F,
        "u": 0x20, "[": 0x21, "i": 0x22, "p": 0x23, "return": 0x24, "enter": 0x24,
        "l": 0x25, "j": 0x26, "'": 0x27, "k": 0x28, ";": 0x29, "\\": 0x2A, ",": 0x2B,
        "/": 0x2C, "n": 0x2D, "m": 0x2E, ".": 0x2F, "tab": 0x30, "space": 0x31,
        "`": 0x32, "delete": 0x33, "backspace": 0x33, "escape": 0x35, "esc": 0x35,
        "f1": 0x7A, "f2": 0x78, "f3": 0x63, "f4": 0x76, "f5": 0x60, "f6": 0x61,
        "f7": 0x62, "f8": 0x64, "f9": 0x65, "f10": 0x6D, "f11": 0x67, "f12": 0x6F,
        "home": 0x73, "pageup": 0x74, "forwarddelete": 0x75, "end": 0x77,
        "pagedown": 0x79, "left": 0x7B, "right": 0x7C, "down": 0x7D, "up": 0x7E,
    ]
}
