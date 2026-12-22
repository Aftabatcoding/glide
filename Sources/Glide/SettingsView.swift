import AppKit
import Foundation
import GlideCore

/// Programmatic AppKit settings panel for Glide.
///
/// Pure AppKit + Auto Layout (no SwiftUI and no nib) so it compiles with the
/// package's macOS 13 deployment target and needs no Xcode UI builder.
///
/// Three tabs:
/// - Feel: sliders for speed / acceleration / inertia / response, direction,
///   points per wheel line, stop-on-reverse and momentum-phase toggles.
/// - Profiles: add or remove per-app profiles from the running applications.
/// - Calibration: four quick questions that nudge the current feel via
///   `CalibrationAdvisor`, plus a scrollable test pad to feel the result.
///
/// Every edit is applied to the in-memory `Config`, sent to `onConfigChange`
/// (which persists it and applies it to `EventTap` immediately) and reflected in
/// `config.json`.
final class SettingsWindow: NSWindow {

    // MARK: State

    private var config: Config = .default
    private var onConfigChange: (Config) -> Void = { _ in }
    private var isSyncing = false
    /// Profile edited by the Feel and Calibration tabs; nil means the Default
    /// (global) feel that applies to every app without a profile.
    private var selectedScopeProfileID: UUID?
    /// Profile selected in the Profiles tab.
    private var managedProfileID: UUID?

    // MARK: Containers

    private let tabView = NSTabView(frame: .zero)
    private let feelTabView = NSView(frame: NSRect(x: 0, y: 0, width: 620, height: 590))
    private let profilesTabView = NSView(frame: NSRect(x: 0, y: 0, width: 620, height: 590))
    private let calibrationTabView = NSView(frame: NSRect(x: 0, y: 0, width: 620, height: 590))

    // MARK: Feel controls

    private let scopePopUp = NSPopUpButton(frame: .zero, pullsDown: false)

    private let speedSlider = NSSlider(value: 1.0, minValue: 0.1, maxValue: 5.0, target: nil, action: nil)
    private let accelSlider = NSSlider(value: 0.5, minValue: 0.0, maxValue: 1.0, target: nil, action: nil)
    private let inertiaSlider = NSSlider(value: 0.55, minValue: 0.0, maxValue: 1.0, target: nil, action: nil)
    private let responseSlider = NSSlider(value: 0.6, minValue: 0.0, maxValue: 1.0, target: nil, action: nil)
    private let pixelsSlider = NSSlider(value: 40, minValue: 5, maxValue: 120, target: nil, action: nil)

    private let speedValue = NSTextField(labelWithString: "1.00")
    private let accelValue = NSTextField(labelWithString: "0.50")
    private let inertiaValue = NSTextField(labelWithString: "0.55")
    private let responseValue = NSTextField(labelWithString: "0.60")
    private let pixelsValue = NSTextField(labelWithString: "40 pt")

    private let directionControl = NSSegmentedControl(
        labels: ["Traditional", "Natural"],
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let stopOnReverseCheck = NSButton(
        checkboxWithTitle: "Stop when scrolling reverses",
        target: nil,
        action: nil
    )
    private let emitMomentumCheck = NSButton(
        checkboxWithTitle: "Emit momentum-phase events (some apps may double-scroll)",
        target: nil,
        action: nil
    )
    private let resetFeelButton = NSButton(title: "Reset Feel to Defaults", target: nil, action: nil)

    // MARK: Profiles controls

    private let profilesPopUp = NSPopUpButton(frame: .zero, pullsDown: false)
    private let runningAppsPopUp = NSPopUpButton(frame: .zero, pullsDown: false)
    private let profileNameField = NSTextField(string: "")
    private let addProfileButton = NSButton(title: "Add Profile for App", target: nil, action: nil)
    private let editProfileButton = NSButton(title: "Edit This Profile's Feel", target: nil, action: nil)
    private let removeProfileButton = NSButton(title: "Remove Profile", target: nil, action: nil)
    private let profileDetailLabel = NSTextField(wrappingLabelWithString: "")
    private let profileStatusLabel = NSTextField(wrappingLabelWithString: "")

    // MARK: Calibration controls

    private let calibrationScopeLabel = NSTextField(wrappingLabelWithString: "")
    private let calSpeedControl = NSSegmentedControl(
        labels: ["Slower", "Keep", "Faster"],
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let calInertiaControl = NSSegmentedControl(
        labels: ["Shorter", "Keep", "Longer"],
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let calResponseControl = NSSegmentedControl(
        labels: ["Floatier", "Keep", "Snappier"],
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let calAccelControl = NSSegmentedControl(
        labels: ["Calmer", "Keep", "Boosted"],
        trackingMode: .selectOne,
        target: nil,
        action: nil
    )
    private let applyCalibrationButton = NSButton(title: "Apply Calibration", target: nil, action: nil)
    private let resetCalibrationButton = NSButton(title: "Reset Choices", target: nil, action: nil)
    private let calibrationPreviewLabel = NSTextField(wrappingLabelWithString: "")
    private let calibrationStatusLabel = NSTextField(wrappingLabelWithString: "")
    private let testPad = NSScrollView(frame: .zero)

    // MARK: Init

    convenience init(config: Config, onConfigChange: @escaping (Config) -> Void) {
        self.init(
            contentRect: NSRect(x: 0, y: 0, width: 664, height: 680),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        self.config = config
        self.onConfigChange = onConfigChange

        title = "Glide Settings"
        isReleasedWhenClosed = false
        center()

        configureTabs()
        buildFeelTab()
        buildProfilesTab()
        buildCalibrationTab()
        reloadAll()
    }

    // MARK: Public API

    /// Replaces the edited config (e.g. when the window is reopened).
    func loadConfig(_ newConfig: Config) {
        config = newConfig
        reloadAll()
    }

    // MARK: Layout helpers

    private func makeSectionLabel(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    private func makeHelpLabel(_ text: String) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = NSFont.systemFont(ofSize: 12)
        label.textColor = .secondaryLabelColor
        label.translatesAutoresizingMaskIntoConstraints = false
        label.widthAnchor.constraint(equalToConstant: 548).isActive = true
        return label
    }

    private func makeRow(_ views: [NSView], spacing: CGFloat = 10) -> NSStackView {
        let stack = NSStackView(views: views)
        stack.orientation = .horizontal
        stack.alignment = .centerY
        stack.spacing = spacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }

    private func makeControlRow(title: String, control: NSView) -> NSStackView {
        let label = NSTextField(labelWithString: title)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.widthAnchor.constraint(equalToConstant: 170).isActive = true
        control.translatesAutoresizingMaskIntoConstraints = false
        return makeRow([label, control])
    }

    private func makeSliderRow(title: String, slider: NSSlider, value: NSTextField) -> NSStackView {
        slider.translatesAutoresizingMaskIntoConstraints = false
        slider.widthAnchor.constraint(equalToConstant: 260).isActive = true
        slider.isContinuous = false

        value.translatesAutoresizingMaskIntoConstraints = false
        value.alignment = .right
        value.font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        value.widthAnchor.constraint(equalToConstant: 64).isActive = true

        return makeControlRowWithControlWidth(title: title, control: makeRow([slider, value], spacing: 8))
    }

    private func makeControlRowWithControlWidth(title: String, control: NSView) -> NSStackView {
        let label = NSTextField(labelWithString: title)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.widthAnchor.constraint(equalToConstant: 170).isActive = true
        return makeRow([label, control])
    }

    private func makeVerticalStack(in container: NSView, views: [NSView]) -> NSStackView {
        let stack = NSStackView(views: views)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 18),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: container.trailingAnchor, constant: -20),
        ])
        return stack
    }

    private func configureTabs() {
        guard let content = contentView else { return }

        tabView.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(tabView)
        NSLayoutConstraint.activate([
            tabView.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 12),
            tabView.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -12),
            tabView.topAnchor.constraint(equalTo: content.topAnchor, constant: 12),
            tabView.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -12),
        ])

        tabView.addTabViewItem(makeTabItem(identifier: "feel", label: "Feel", view: feelTabView))
        tabView.addTabViewItem(makeTabItem(identifier: "profiles", label: "Profiles", view: profilesTabView))
        tabView.addTabViewItem(makeTabItem(identifier: "calibration", label: "Calibration", view: calibrationTabView))
    }

    private func makeTabItem(identifier: String, label: String, view: NSView) -> NSTabViewItem {
        let item = NSTabViewItem(identifier: identifier)
        item.label = label
        item.view = view
        return item
    }

    // MARK: Feel tab

    private func buildFeelTab() {
        scopePopUp.target = self
        scopePopUp.action = #selector(scopeChanged(_:))
        scopePopUp.translatesAutoresizingMaskIntoConstraints = false
        scopePopUp.widthAnchor.constraint(equalToConstant: 320).isActive = true

        for slider in [speedSlider, accelSlider, inertiaSlider, responseSlider, pixelsSlider] {
            slider.target = self
            slider.action = #selector(feelControlChanged(_:))
            slider.isContinuous = false
        }

        directionControl.target = self
        directionControl.action = #selector(feelControlChanged(_:))
        directionControl.selectedSegment = 0

        for checkbox in [stopOnReverseCheck, emitMomentumCheck] {
            checkbox.target = self
            checkbox.action = #selector(feelControlChanged(_:))
            checkbox.translatesAutoresizingMaskIntoConstraints = false
        }

        resetFeelButton.target = self
        resetFeelButton.action = #selector(resetFeel(_:))
        resetFeelButton.translatesAutoresizingMaskIntoConstraints = false

        let header = makeSectionLabel("Scroll Feel")
        let help = makeHelpLabel(
            "Tune how wheel input moves content. Changes apply immediately to the running tap and are saved to config.json."
        )
        let scopeRow = makeControlRow(title: "Apply to", control: scopePopUp)
        let speedRow = makeSliderRow(title: "Speed", slider: speedSlider, value: speedValue)
        let accelRow = makeSliderRow(title: "Acceleration", slider: accelSlider, value: accelValue)
        let inertiaRow = makeSliderRow(title: "Inertia (glide length)", slider: inertiaSlider, value: inertiaValue)
        let responseRow = makeSliderRow(title: "Response (snappiness)", slider: responseSlider, value: responseValue)
        let directionRow = makeControlRow(title: "Direction", control: directionControl)
        let pixelsRow = makeSliderRow(title: "Points per wheel line", slider: pixelsSlider, value: pixelsValue)
        let resetRow = makeRow([resetFeelButton])

        _ = makeVerticalStack(in: feelTabView, views: [
            header,
            help,
            scopeRow,
            speedRow,
            accelRow,
            inertiaRow,
            responseRow,
            directionRow,
            pixelsRow,
            stopOnReverseCheck,
            emitMomentumCheck,
            resetRow,
        ])
    }

    // MARK: Profiles tab

    private func buildProfilesTab() {
        profilesPopUp.target = self
        profilesPopUp.action = #selector(profilesSelectionChanged(_:))
        profilesPopUp.translatesAutoresizingMaskIntoConstraints = false
        profilesPopUp.widthAnchor.constraint(equalToConstant: 360).isActive = true

        runningAppsPopUp.translatesAutoresizingMaskIntoConstraints = false
        runningAppsPopUp.widthAnchor.constraint(equalToConstant: 360).isActive = true

        profileNameField.placeholderString = "Optional — defaults to app name"
        profileNameField.translatesAutoresizingMaskIntoConstraints = false
        profileNameField.widthAnchor.constraint(equalToConstant: 360).isActive = true

        addProfileButton.target = self
        addProfileButton.action = #selector(addProfile(_:))
        editProfileButton.target = self
        editProfileButton.action = #selector(editSelectedProfile(_:))
        removeProfileButton.target = self
        removeProfileButton.action = #selector(removeProfile(_:))
        for button in [addProfileButton, editProfileButton, removeProfileButton] {
            button.translatesAutoresizingMaskIntoConstraints = false
        }

        for label in [profileDetailLabel, profileStatusLabel] {
            label.font = NSFont.systemFont(ofSize: 12)
            label.translatesAutoresizingMaskIntoConstraints = false
            label.widthAnchor.constraint(equalToConstant: 548).isActive = true
        }
        profileDetailLabel.textColor = .labelColor
        profileStatusLabel.textColor = .secondaryLabelColor

        let header = makeSectionLabel("Per-App Profiles")
        let help = makeHelpLabel(
            "A profile overrides feel and button bindings only while its app is frontmost. Pick a running app, add a profile, then edit its feel in the Feel tab or with Calibration."
        )
        let profilesRow = makeControlRow(title: "Existing profiles", control: profilesPopUp)
        let appsRow = makeControlRow(title: "Application", control: runningAppsPopUp)
        let nameRow = makeControlRow(title: "Profile name", control: profileNameField)
        let buttonsRow = makeRow([addProfileButton, editProfileButton, removeProfileButton], spacing: 8)

        _ = makeVerticalStack(in: profilesTabView, views: [
            header,
            help,
            profilesRow,
            appsRow,
            nameRow,
            buttonsRow,
            profileDetailLabel,
            profileStatusLabel,
        ])
    }

    // MARK: Calibration tab

    private func buildCalibrationTab() {
        let choices = [calSpeedControl, calInertiaControl, calResponseControl, calAccelControl]
        for control in choices {
            control.selectedSegment = 1
            control.target = self
            control.action = #selector(calibrationChoiceChanged(_:))
            control.translatesAutoresizingMaskIntoConstraints = false
        }

        applyCalibrationButton.target = self
        applyCalibrationButton.action = #selector(applyCalibration(_:))
        resetCalibrationButton.target = self
        resetCalibrationButton.action = #selector(resetCalibrationChoices(_:))
        for button in [applyCalibrationButton, resetCalibrationButton] {
            button.translatesAutoresizingMaskIntoConstraints = false
        }

        for label in [calibrationScopeLabel, calibrationPreviewLabel, calibrationStatusLabel] {
            label.font = NSFont.systemFont(ofSize: 12)
            label.translatesAutoresizingMaskIntoConstraints = false
            label.widthAnchor.constraint(equalToConstant: 548).isActive = true
        }
        calibrationPreviewLabel.textColor = .labelColor
        calibrationStatusLabel.textColor = .secondaryLabelColor

        testPad.translatesAutoresizingMaskIntoConstraints = false
        testPad.borderType = .bezelBorder
        testPad.hasVerticalScroller = true
        testPad.hasHorizontalScroller = false
        testPad.autohidesScrollers = true
        testPad.drawsBackground = true
        testPad.widthAnchor.constraint(equalToConstant: 548).isActive = true
        testPad.heightAnchor.constraint(equalToConstant: 150).isActive = true

        let ruler = CalibrationRulerView(frame: NSRect(x: 0, y: 0, width: 520, height: 1800))
        ruler.autoresizingMask = [.width]
        testPad.documentView = ruler

        let header = makeSectionLabel("Guided Calibration")
        let help = makeHelpLabel(
            "Answer four questions about the current feel, then apply. The test pad below follows the Default feel while Glide is frontmost; to test an app profile, scroll inside that app."
        )
        let speedRow = makeControlRow(title: "Scroll distance", control: calSpeedControl)
        let inertiaRow = makeControlRow(title: "Glide after flick", control: calInertiaControl)
        let responseRow = makeControlRow(title: "Settle feel", control: calResponseControl)
        let accelRow = makeControlRow(title: "Fast-flick boost", control: calAccelControl)
        let buttonsRow = makeRow([applyCalibrationButton, resetCalibrationButton], spacing: 8)
        let padHeader = makeSectionLabel("Test Pad")

        _ = makeVerticalStack(in: calibrationTabView, views: [
            header,
            help,
            calibrationScopeLabel,
            speedRow,
            inertiaRow,
            responseRow,
            accelRow,
            buttonsRow,
            calibrationPreviewLabel,
            calibrationStatusLabel,
            padHeader,
            testPad,
        ])
    }

    // MARK: Reloading

    private func reloadAll() {
        reloadRunningApps()
        reloadProfileMenus()
        reloadFeelControls()
    }

    private func reloadRunningApps() {
        isSyncing = true
        defer { isSyncing = false }

        let previous = runningAppsPopUp.selectedItem?.representedObject as? String
        runningAppsPopUp.removeAllItems()

        let apps = NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }
            .sorted { ($0.localizedName ?? "") < ($1.localizedName ?? "") }

        var seen = Set<String>()
        for app in apps {
            guard let bundleID = app.bundleIdentifier, !seen.contains(bundleID) else { continue }
            seen.insert(bundleID)
            runningAppsPopUp.addItem(withTitle: app.localizedName ?? bundleID)
            runningAppsPopUp.lastItem?.representedObject = bundleID
        }

        if runningAppsPopUp.numberOfItems == 0 {
            runningAppsPopUp.addItem(withTitle: "No running apps")
        }

        if let previous,
           let index = runningAppsPopUp.itemArray.firstIndex(where: { ($0.representedObject as? String) == previous }) {
            runningAppsPopUp.selectItem(at: index)
        } else {
            runningAppsPopUp.selectItem(at: 0)
        }
    }

    private func reloadProfileMenus() {
        isSyncing = true
        defer { isSyncing = false }

        // Feel/Calibration scope popup: Default + every profile.
        scopePopUp.removeAllItems()
        scopePopUp.addItem(withTitle: "Default (all apps)")
        scopePopUp.lastItem?.representedObject = ""
        for profile in config.profiles {
            scopePopUp.addItem(withTitle: profile.name)
            scopePopUp.lastItem?.representedObject = profile.id.uuidString
        }
        if let id = selectedScopeProfileID,
           let index = scopePopUp.itemArray.firstIndex(where: { ($0.representedObject as? String) == id.uuidString }) {
            scopePopUp.selectItem(at: index)
        } else {
            selectedScopeProfileID = nil
            scopePopUp.selectItem(at: 0)
        }

        // Profiles tab popup: only app profiles.
        profilesPopUp.removeAllItems()
        for profile in config.profiles {
            let apps = profile.app.bundleIDs.joined(separator: ", ")
            profilesPopUp.addItem(withTitle: "\(profile.name) — \(apps)")
            profilesPopUp.lastItem?.representedObject = profile.id.uuidString
        }

        let hasProfiles = !config.profiles.isEmpty
        profilesPopUp.isEnabled = hasProfiles
        editProfileButton.isEnabled = hasProfiles
        removeProfileButton.isEnabled = hasProfiles

        if hasProfiles {
            if let id = managedProfileID, config.profile(id: id) == nil {
                managedProfileID = nil
            }
            if managedProfileID == nil {
                managedProfileID = config.profiles.first?.id
            }
            if let id = managedProfileID,
               let index = profilesPopUp.itemArray.firstIndex(where: { ($0.representedObject as? String) == id.uuidString }) {
                profilesPopUp.selectItem(at: index)
            }
        } else {
            managedProfileID = nil
        }

        updateProfileDetail()
        updateCalibrationScopeLabel()
    }

    private func reloadFeelControls() {
        isSyncing = true
        defer { isSyncing = false }

        let feel = config.feel(forProfileID: selectedScopeProfileID)
        speedSlider.doubleValue = feel.speed
        accelSlider.doubleValue = feel.acceleration
        inertiaSlider.doubleValue = feel.inertia
        responseSlider.doubleValue = feel.response
        pixelsSlider.doubleValue = feel.pixelsPerLine
        directionControl.selectedSegment = feel.direction == .natural ? 1 : 0
        stopOnReverseCheck.state = feel.stopOnReverse ? .on : .off
        emitMomentumCheck.state = feel.emitMomentumPhase ? .on : .off

        speedValue.stringValue = format(feel.speed)
        accelValue.stringValue = format(feel.acceleration)
        inertiaValue.stringValue = format(feel.inertia)
        responseValue.stringValue = format(feel.response)
        pixelsValue.stringValue = String(format: "%.0f pt", feel.pixelsPerLine)

        updateProfileDetail()
        updateCalibrationScopeLabel()
        updateCalibrationPreview()
    }

    private func format(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    private func scopeName(_ id: UUID?) -> String {
        guard let id, let profile = config.profile(id: id) else {
            return "Default (all apps)"
        }
        return profile.name
    }

    private func updateProfileDetail() {
        guard let id = managedProfileID, let profile = config.profile(id: id) else {
            profileDetailLabel.stringValue = config.profiles.isEmpty
                ? "No app profiles yet. Choose a running app above and click Add Profile for App."
                : "Select a profile to see its details."
            return
        }
        let feel = (profile.feel ?? config.effectiveGlobalFeel).sanitized()
        let apps = profile.app.bundleIDs.isEmpty ? "any app" : profile.app.bundleIDs.joined(separator: ", ")
        profileDetailLabel.stringValue =
            "\(profile.name) — \(apps)\nSpeed \(format(feel.speed)) · Accel \(format(feel.acceleration)) · Inertia \(format(feel.inertia)) · Response \(format(feel.response)) · \(feel.direction.rawValue)"
    }

    private func updateCalibrationScopeLabel() {
        calibrationScopeLabel.stringValue = "Calibration target: \(scopeName(selectedScopeProfileID))"
    }

    private func updateCalibrationPreview() {
        let current = config.feel(forProfileID: selectedScopeProfileID)
        let predicted = CalibrationAdvisor.apply(currentCalibrationAnswers(), to: current)
        calibrationPreviewLabel.stringValue =
            "After applying: speed \(format(predicted.speed)) · accel \(format(predicted.acceleration)) · inertia \(format(predicted.inertia)) · response \(format(predicted.response))"
    }

    // MARK: Feel actions

    @objc private func scopeChanged(_ sender: Any?) {
        guard !isSyncing else { return }
        if let raw = scopePopUp.selectedItem?.representedObject as? String,
           !raw.isEmpty,
           let id = UUID(uuidString: raw) {
            selectedScopeProfileID = id
            managedProfileID = id
        } else {
            selectedScopeProfileID = nil
        }
        reloadProfileMenus()
        reloadFeelControls()
    }

    @objc private func feelControlChanged(_ sender: Any?) {
        guard !isSyncing else { return }
        commitFeelFromControls()
    }

    private func commitFeelFromControls() {
        let feel = Feel(
            speed: speedSlider.doubleValue,
            acceleration: accelSlider.doubleValue,
            inertia: inertiaSlider.doubleValue,
            response: responseSlider.doubleValue,
            direction: directionControl.selectedSegment == 1 ? .natural : .traditional,
            pixelsPerLine: pixelsSlider.doubleValue,
            stopOnReverse: stopOnReverseCheck.state == .on,
            emitMomentumPhase: emitMomentumCheck.state == .on
        )
        config.setFeel(feel, forProfileID: selectedScopeProfileID)
        commitConfig()
    }

    @objc private func resetFeel(_ sender: Any?) {
        config.setFeel(.default, forProfileID: selectedScopeProfileID)
        commitConfig()
    }

    /// Pushes `config` to the owner, refreshes the UI from the sanitised values
    /// and keeps the tab state in sync.
    private func commitConfig() {
        reloadProfileMenus()
        reloadFeelControls()
        onConfigChange(config)
    }

    // MARK: Profile actions

    @objc private func profilesSelectionChanged(_ sender: Any?) {
        guard !isSyncing else { return }
        if let raw = profilesPopUp.selectedItem?.representedObject as? String,
           let id = UUID(uuidString: raw) {
            managedProfileID = id
        }
        updateProfileDetail()
    }

    @objc private func addProfile(_ sender: Any?) {
        guard let bundleID = runningAppsPopUp.selectedItem?.representedObject as? String, !bundleID.isEmpty else {
            profileStatusLabel.stringValue = "No running application selected."
            return
        }
        let appName = runningAppsPopUp.selectedItem?.title ?? bundleID

        if let existing = config.profile(matchingBundleID: bundleID) {
            managedProfileID = existing.id
            selectedScopeProfileID = existing.id
            profileStatusLabel.stringValue = "A profile for \(appName) already exists — selected it."
            commitConfig()
            return
        }

        let typedName = profileNameField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = typedName.isEmpty ? appName : typedName
        let newID = config.addProfile(name: name, bundleIDs: [bundleID], feel: config.effectiveGlobalFeel)
        managedProfileID = newID
        selectedScopeProfileID = newID
        profileNameField.stringValue = ""
        profileStatusLabel.stringValue = "Added profile for \(appName). Adjust its feel in the Feel tab."
        commitConfig()
    }

    @objc private func editSelectedProfile(_ sender: Any?) {
        guard let id = managedProfileID, config.profile(id: id) != nil else { return }
        selectedScopeProfileID = id
        commitConfig()
        tabView.selectTabViewItem(withIdentifier: "feel")
    }

    @objc private func removeProfile(_ sender: Any?) {
        guard let id = managedProfileID, let profile = config.profile(id: id) else { return }
        let removedName = profile.name
        config.removeProfile(id: id)
        if selectedScopeProfileID == id {
            selectedScopeProfileID = nil
        }
        managedProfileID = config.profiles.first?.id
        profileStatusLabel.stringValue = "Removed \(removedName)."
        commitConfig()
    }

    // MARK: Calibration actions

    @objc private func calibrationChoiceChanged(_ sender: Any?) {
        guard !isSyncing else { return }
        updateCalibrationPreview()
    }

    private func adjustment(for control: NSSegmentedControl) -> CalibrationAdjustment {
        switch control.selectedSegment {
        case 0: return .decrease
        case 2: return .increase
        default: return .keep
        }
    }

    private func currentCalibrationAnswers() -> CalibrationAnswers {
        CalibrationAnswers(
            speed: adjustment(for: calSpeedControl),
            inertia: adjustment(for: calInertiaControl),
            response: adjustment(for: calResponseControl),
            acceleration: adjustment(for: calAccelControl)
        )
    }

    @objc private func applyCalibration(_ sender: Any?) {
        let current = config.feel(forProfileID: selectedScopeProfileID)
        let result = CalibrationAdvisor.apply(currentCalibrationAnswers(), to: current)
        config.setFeel(result, forProfileID: selectedScopeProfileID)
        calibrationStatusLabel.stringValue =
            "Applied to \(scopeName(selectedScopeProfileID)). Scroll in the pad or an app to check the new feel."
        commitConfig()
    }

    @objc private func resetCalibrationChoices(_ sender: Any?) {
        isSyncing = true
        for control in [calSpeedControl, calInertiaControl, calResponseControl, calAccelControl] {
            control.selectedSegment = 1
        }
        isSyncing = false
        updateCalibrationPreview()
        calibrationStatusLabel.stringValue = "Choices reset. Nothing applied yet."
    }
}

// MARK: - Test pad ruler

/// A tall, flipped ruler drawn inside the calibration tab's scroll view. The
/// scroll view receives Glide's synthesized pixel scrolls, so scrolling over the
/// pad exercises the real engine output with the current Default feel.
final class CalibrationRulerView: NSView {

    override var isFlipped: Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.textBackgroundColor.setFill()
        bounds.fill()

        let width = bounds.width
        let height = bounds.height
        guard width > 0, height > 0 else { return }

        NSColor.controlBackgroundColor.setFill()
        var bandY: CGFloat = 0
        var band = 0
        while bandY < height {
            if band % 2 == 0 {
                NSRect(x: 0, y: bandY, width: width, height: 100).fill()
            }
            bandY += 100
            band += 1
        }

        let ticks = NSBezierPath()
        ticks.lineWidth = 1
        var y: CGFloat = 0
        var index = 0
        while y <= height {
            let x: CGFloat
            switch index % 10 {
            case 0: x = 20
            case 5: x = 40
            default: x = 60
            }
            ticks.move(to: NSPoint(x: x, y: y))
            ticks.line(to: NSPoint(x: width, y: y))
            y += 10
            index += 1
        }
        NSColor.separatorColor.setStroke()
        ticks.stroke()
    }
}
