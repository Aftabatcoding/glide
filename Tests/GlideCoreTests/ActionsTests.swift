import XCTest
@testable import GlideCore

final class KeystrokeSpecTests: XCTestCase {

    func testParsesCommandShiftT() {
        let spec = KeystrokeSpec(parsing: "Cmd+Shift+T")
        XCTAssertEqual(spec?.key, "t")
        XCTAssertEqual(spec?.modifiers, ["cmd", "shift"])
    }

    func testAliasesAndOrder() {
        let spec = KeystrokeSpec(parsing: "option+command+space")
        XCTAssertEqual(spec?.key, "space")
        XCTAssertEqual(spec?.modifiers, ["cmd", "opt"])
    }

    func testSingleKey() {
        let spec = KeystrokeSpec(parsing: "escape")
        XCTAssertEqual(spec?.key, "escape")
        XCTAssertEqual(spec?.modifiers, [])
    }

    func testDeduplicatesModifiers() {
        let spec = KeystrokeSpec(parsing: "cmd+command+k")
        XCTAssertEqual(spec?.modifiers, ["cmd"])
        XCTAssertEqual(spec?.key, "k")
    }

    func testUnknownModifierIsRejected() {
        XCTAssertNil(KeystrokeSpec(parsing: "hyper+k"))
    }

    func testEmptyIsRejected() {
        XCTAssertNil(KeystrokeSpec(parsing: ""))
        XCTAssertNil(KeystrokeSpec(parsing: "cmd+"))
    }

    func testDescriptionRoundTrips() {
        let spec = KeystrokeSpec(parsing: "cmd+shift+t")
        XCTAssertEqual(spec?.description, "cmd+shift+t")
    }
}

final class MouseButtonCodingTests: XCTestCase {

    func testEncodesAndDecodesAsName() throws {
        let data = try JSONEncoder().encode([MouseButton.middle, .back, .forward])
        let text = String(decoding: data, as: UTF8.self)
        XCTAssertEqual(text, #"["middle","back","forward"]"#)

        let decoded = try JSONDecoder().decode([MouseButton].self, from: data)
        XCTAssertEqual(decoded, [.middle, .back, .forward])
    }

    func testDecodesLegacyNumericValues() throws {
        let json = Data("[0,1,2,3,4]".utf8)
        let decoded = try JSONDecoder().decode([MouseButton].self, from: json)
        XCTAssertEqual(decoded, [.left, .right, .middle, .back, .forward])
    }

    func testConfigRoundTripWithNamedButtons() throws {
        var config = Config.default
        config.global.bindings = [
            Binding(button: .middle, trigger: .click, action: .systemAction("missionControl"))
        ]
        let data = try ConfigStore.encode(config)
        let text = String(decoding: data, as: UTF8.self)
        XCTAssertTrue(text.contains("middle"))

        let decoded = try ConfigStore.decode(data)
        XCTAssertEqual(decoded.global.bindings.count, 1)
        XCTAssertEqual(decoded.global.bindings.first?.button, .middle)
    }

    func testRejectsUnknownButton() {
        let json = Data(#"["sideways"]"#.utf8)
        XCTAssertThrowsError(try JSONDecoder().decode([MouseButton].self, from: json))
    }
}

final class SampleConfigTests: XCTestCase {

    func testSampleConfigDecodesCleanly() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Examples/config.sample.json")
        let data = try Data(contentsOf: url)
        let config = try ConfigStore.decode(data)

        XCTAssertEqual(config.global.bindings.count, 6)
        XCTAssertEqual(config.profiles.count, 1)
        XCTAssertEqual(config.profiles.first?.name, "Figma — finer scroll")
        XCTAssertEqual(config.profiles.first?.feel?.speed, 0.8)
        XCTAssertTrue(config.global.bindings.contains { $0.button == .middle && $0.trigger == .clickDrag })
    }
}
