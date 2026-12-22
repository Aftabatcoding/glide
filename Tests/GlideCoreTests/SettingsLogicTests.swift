import XCTest
@testable import GlideCore

final class SettingsLogicTests: XCTestCase {

    // MARK: Feel editing

    func testEffectiveGlobalFeelDefaultsAndSanitizes() {
        var config = Config.default
        XCTAssertEqual(config.effectiveGlobalFeel, Feel.default)

        config.setFeel(Feel(speed: 99, acceleration: -2, inertia: 3, response: -1, pixelsPerLine: 0), forProfileID: nil)
        let stored = config.effectiveGlobalFeel
        XCTAssertEqual(stored.speed, 5.0)
        XCTAssertEqual(stored.acceleration, 0)
        XCTAssertEqual(stored.inertia, 1)
        XCTAssertEqual(stored.response, 0)
        XCTAssertEqual(stored.pixelsPerLine, 1)
    }

    func testProfileInheritsGlobalFeelUntilItHasItsOwn() {
        var config = Config(global: Profile(name: "Default", feel: Feel(speed: 1.5)))
        let id = config.addProfile(name: "Figma", bundleIDs: ["com.figma.Desktop"])
        XCTAssertNil(config.profile(id: id)?.feel)

        // No own feel yet: reads the global feel.
        XCTAssertEqual(config.feel(forProfileID: id).speed, 1.5)

        config.setFeel(Feel(speed: 0.6, acceleration: 0.2), forProfileID: id)
        XCTAssertEqual(config.feel(forProfileID: id).speed, 0.6)
        XCTAssertEqual(config.feel(forProfileID: id).acceleration, 0.2)

        // Editing the profile leaves the global feel alone, and vice versa.
        XCTAssertEqual(config.effectiveGlobalFeel.speed, 1.5)
        config.setFeel(Feel(speed: 1.8), forProfileID: nil)
        XCTAssertEqual(config.feel(forProfileID: id).speed, 0.6)
        XCTAssertEqual(config.effectiveGlobalFeel.speed, 1.8)
    }

    func testProfileLookupByBundleID() {
        var config = Config.default
        let safariID = config.addProfile(name: "Safari", bundleIDs: ["com.apple.Safari"], feel: Feel(speed: 1.1))
        _ = config.addProfile(name: "Figma", bundleIDs: ["com.figma.Desktop"], feel: Feel(speed: 0.7))

        XCTAssertEqual(config.profile(matchingBundleID: "com.apple.Safari")?.id, safariID)
        XCTAssertEqual(config.profile(matchingBundleID: "com.figma.Desktop")?.name, "Figma")
        XCTAssertNil(config.profile(matchingBundleID: "com.example.absent"))
        XCTAssertNil(config.profile(id: UUID()))
        XCTAssertNil(config.profile(id: nil))
    }

    // MARK: Resolver + persistence round-trip

    func testEditedProfileResolvesForItsAppAndPersists() throws {
        var config = Config(global: Profile(name: "Default", feel: Feel(speed: 1.2)))
        let id = config.addProfile(name: "Figma", bundleIDs: ["com.figma.Desktop"])
        config.setFeel(Feel(speed: 0.7, inertia: 0.4), forProfileID: id)

        let resolver = ProfileResolver(config: config)
        XCTAssertEqual(resolver.resolve(bundleID: "com.figma.Desktop", device: nil).feel?.speed, 0.7)
        XCTAssertEqual(resolver.resolve(bundleID: "com.apple.Safari", device: nil).feel?.speed, 1.2)

        let data = try ConfigStore.encode(config)
        let decoded = try ConfigStore.decode(data)
        XCTAssertEqual(decoded, config)
        XCTAssertEqual(decoded.feel(forProfileID: id).speed, 0.7)
        XCTAssertEqual(decoded.effectiveGlobalFeel.speed, 1.2)
        XCTAssertEqual(decoded.profile(matchingBundleID: "com.figma.Desktop")?.id, id)
    }

    func testRemovedProfileFallsBackToGlobal() {
        var config = Config(global: Profile(name: "Default", feel: Feel(speed: 1.3)))
        let id = config.addProfile(name: "Figma", bundleIDs: ["com.figma.Desktop"], feel: Feel(speed: 0.5))
        config.removeProfile(id: id)

        XCTAssertNil(config.profile(id: id))
        XCTAssertNil(config.profile(matchingBundleID: "com.figma.Desktop"))
        let resolved = ProfileResolver(config: config).resolve(bundleID: "com.figma.Desktop", device: nil)
        XCTAssertEqual(resolved.feel?.speed, 1.3)
    }

    // MARK: Calibration

    func testCalibrationKeepLeavesFeelUnchanged() {
        let feel = Feel(speed: 1.4, acceleration: 0.3, inertia: 0.45, response: 0.75)
        let result = CalibrationAdvisor.apply(CalibrationAnswers(), to: feel)
        XCTAssertEqual(result, feel.sanitized())
    }

    func testCalibrationMovesEachKnobInTheChosenDirection() {
        let base = Feel(speed: 1.0, acceleration: 0.5, inertia: 0.5, response: 0.5)

        let up = CalibrationAdvisor.apply(
            CalibrationAnswers(speed: .increase, inertia: .increase, response: .increase, acceleration: .increase),
            to: base
        )
        XCTAssertEqual(up.speed, 1.25, accuracy: 1e-9)
        XCTAssertEqual(up.inertia, 0.65, accuracy: 1e-9)
        XCTAssertEqual(up.response, 0.65, accuracy: 1e-9)
        XCTAssertEqual(up.acceleration, 0.65, accuracy: 1e-9)

        let down = CalibrationAdvisor.apply(
            CalibrationAnswers(speed: .decrease, inertia: .decrease, response: .decrease, acceleration: .decrease),
            to: base
        )
        XCTAssertEqual(down.speed, 0.8, accuracy: 1e-9)
        XCTAssertEqual(down.inertia, 0.35, accuracy: 1e-9)
        XCTAssertEqual(down.response, 0.35, accuracy: 1e-9)
        XCTAssertEqual(down.acceleration, 0.35, accuracy: 1e-9)
    }

    func testCalibrationClampsAtRanges() {
        let high = Feel(speed: 4.8, acceleration: 0.95, inertia: 0.95, response: 0.95)
        let raised = CalibrationAdvisor.apply(
            CalibrationAnswers(speed: .increase, inertia: .increase, response: .increase, acceleration: .increase),
            to: high
        )
        XCTAssertEqual(raised.speed, 5.0)
        XCTAssertEqual(raised.inertia, 1.0)
        XCTAssertEqual(raised.response, 1.0)
        XCTAssertEqual(raised.acceleration, 1.0)

        let low = Feel(speed: 0.1, acceleration: 0.05, inertia: 0.05, response: 0.05)
        let lowered = CalibrationAdvisor.apply(
            CalibrationAnswers(speed: .decrease, inertia: .decrease, response: .decrease, acceleration: .decrease),
            to: low
        )
        XCTAssertEqual(lowered.speed, 0.1)
        XCTAssertEqual(lowered.inertia, 0.0)
        XCTAssertEqual(lowered.response, 0.0)
        XCTAssertEqual(lowered.acceleration, 0.0)
    }
}
