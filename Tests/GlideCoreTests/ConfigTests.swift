import XCTest
@testable import GlideCore

final class ConfigTests: XCTestCase {

    func testRoundTrip() throws {
        var config = Config.default
        config.global.feel = Feel(speed: 1.4, inertia: 0.7)
        config.profiles.append(
            Profile(
                name: "Figma",
                app: AppMatch(bundleIDs: ["com.figma.Desktop"]),
                feel: Feel(speed: 0.6, acceleration: 0.2),
                bindings: [
                    Binding(button: .middle, trigger: .clickDrag, action: .none)
                ]
            )
        )

        let data = try ConfigStore.encode(config)
        let decoded = try ConfigStore.decode(data)
        XCTAssertEqual(decoded, config)
        XCTAssertEqual(decoded.schemaVersion, Config.currentSchemaVersion)
    }

    func testRejectsFutureSchema() throws {
        let json = #"{"schemaVersion": 99, "global": {"id": "6F1B2C3D-0000-4000-8000-000000000000", "name": "x", "app": {"bundleIDs": []}, "device": {"devices": []}, "bindings": [], "passThrough": []}, "profiles": []}"#
        XCTAssertThrowsError(try ConfigStore.decode(Data(json.utf8))) { error in
            XCTAssertEqual(error as? ConfigError, .unsupportedSchema(found: 99, supported: 1))
        }
    }

    func testRejectsMalformedJSON() {
        XCTAssertThrowsError(try ConfigStore.decode(Data("not json".utf8)))
    }

    func testSanitizesOutOfRangeValuesOnLoad() throws {
        var config = Config.default
        config.global.feel = Feel(speed: 500, acceleration: -4, inertia: 12, response: 0.5, pixelsPerLine: 99999)

        let data = try ConfigStore.encode(config)
        let decoded = try ConfigStore.decode(data)

        XCTAssertEqual(decoded.global.feel?.speed, 5.0)
        XCTAssertEqual(decoded.global.feel?.acceleration, 0)
        XCTAssertEqual(decoded.global.feel?.inertia, 1)
        XCTAssertEqual(decoded.global.feel?.pixelsPerLine, 400)
    }

    func testResolverPrefersAppProfileOverGlobal() {
        let appProfile = Profile(
            name: "Figma",
            app: AppMatch(bundleIDs: ["com.figma.Desktop"]),
            feel: Feel(speed: 0.5)
        )
        let config = Config(global: Profile(name: "Default", feel: Feel(speed: 1.5)), profiles: [appProfile])
        let resolver = ProfileResolver(config: config)

        let match = resolver.resolve(bundleID: "com.figma.Desktop", device: nil)
        XCTAssertEqual(match.feel?.speed, 0.5)

        let fallback = resolver.resolve(bundleID: "com.apple.Safari", device: nil)
        XCTAssertEqual(fallback.feel?.speed, 1.5)
    }

    func testResolverPrefersMoreSpecificProfile() {
        let appOnly = Profile(
            name: "App",
            app: AppMatch(bundleIDs: ["com.figma.Desktop"]),
            feel: Feel(speed: 0.5)
        )
        let appAndDevice = Profile(
            name: "App+Device",
            app: AppMatch(bundleIDs: ["com.figma.Desktop"]),
            device: DeviceMatch(devices: [DeviceID(vendorID: 0x046D, productID: 0xC52B)]),
            feel: Feel(speed: 0.3)
        )
        let config = Config(profiles: [appAndDevice, appOnly])
        let resolver = ProfileResolver(config: config)

        let specific = resolver.resolve(
            bundleID: "com.figma.Desktop",
            device: DeviceID(vendorID: 0x046D, productID: 0xC52B, locationID: 1)
        )
        XCTAssertEqual(specific.feel?.speed, 0.3)

        let generic = resolver.resolve(
            bundleID: "com.figma.Desktop",
            device: DeviceID(vendorID: 0x1234, productID: 0x5678)
        )
        XCTAssertEqual(generic.feel?.speed, 0.5)
    }

    func testInheritsUnsetFieldsFromGlobal() {
        let appProfile = Profile(
            name: "App",
            app: AppMatch(bundleIDs: ["com.figma.Desktop"]),
            bindings: [Binding(button: .middle, trigger: .click, action: .keystroke("cmd+tab"))]
        )
        let config = Config(global: Profile(name: "Default", feel: Feel(speed: 1.7)), profiles: [appProfile])
        let resolver = ProfileResolver(config: config)

        let resolved = resolver.resolve(bundleID: "com.figma.Desktop", device: nil)
        XCTAssertEqual(resolved.feel?.speed, 1.7)
        XCTAssertEqual(resolved.bindings.count, 1)
    }

    func testDeviceIDStableIgnoresLocation() {
        let a = DeviceID(vendorID: 1, productID: 2, serial: "abc", locationID: 10)
        let b = DeviceID(vendorID: 1, productID: 2, serial: "abc", locationID: 99)
        XCTAssertEqual(a.stable(), b.stable())
        XCTAssertNotEqual(a, b)
    }
}
