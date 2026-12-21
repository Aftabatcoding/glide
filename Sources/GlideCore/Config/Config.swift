import Foundation

// MARK: - Device identity

/// Stable-ish identity for a pointing device.
///
/// Two identical mice cannot be told apart by vendor/product ID alone; `locationID`
/// is a best-effort discriminator that changes on replug and across sleep. Callers
/// must treat `locationID` as a hint, never as a key.
public struct DeviceID: Codable, Hashable, Sendable {
    public var vendorID: Int
    public var productID: Int
    public var serial: String?
    public var locationID: Int?

    public init(vendorID: Int, productID: Int, serial: String? = nil, locationID: Int? = nil) {
        self.vendorID = vendorID
        self.productID = productID
        self.serial = serial
        self.locationID = locationID
    }

    /// Identity without the volatile location component.
    public func stable() -> DeviceID {
        DeviceID(vendorID: vendorID, productID: productID, serial: serial)
    }

    public var displayName: String {
        String(format: "%04x:%04x", vendorID, productID)
    }
}

// MARK: - Matching

public struct AppMatch: Codable, Hashable, Sendable {
    /// Empty means "any application".
    public var bundleIDs: [String]

    public init(bundleIDs: [String] = []) {
        self.bundleIDs = bundleIDs
    }

    public static let any = AppMatch()

    public func matches(_ bundleID: String) -> Bool {
        guard !bundleIDs.isEmpty else { return true }
        return bundleIDs.contains(bundleID)
    }
}

public struct DeviceMatch: Codable, Hashable, Sendable {
    /// Empty means "any device".
    public var devices: [DeviceID]

    public init(devices: [DeviceID] = []) {
        self.devices = devices
    }

    public static let any = DeviceMatch()

    public func matches(_ device: DeviceID?) -> Bool {
        guard !devices.isEmpty else { return true }
        guard let device else { return false }
        let key = device.stable()
        return devices.contains { $0.stable() == key }
    }
}

// MARK: - Profile

public struct Profile: Codable, Hashable, Sendable, Identifiable {
    public var id: UUID
    public var name: String
    public var app: AppMatch
    public var device: DeviceMatch
    public var feel: Feel?
    public var bindings: [Binding]
    public var passThrough: [MouseButton]

    public init(
        id: UUID = UUID(),
        name: String,
        app: AppMatch = .any,
        device: DeviceMatch = .any,
        feel: Feel? = nil,
        bindings: [Binding] = [],
        passThrough: [MouseButton] = []
    ) {
        self.id = id
        self.name = name
        self.app = app
        self.device = device
        self.feel = feel
        self.bindings = bindings
        self.passThrough = passThrough
    }

    /// Higher is more specific. Used to rank overlapping profiles.
    public var specificity: Int {
        let appScore = app.bundleIDs.isEmpty ? 0 : 100
        let deviceScore = device.devices.isEmpty ? 0 : 10
        return appScore + deviceScore
    }
}

// MARK: - Config

public struct Config: Codable, Hashable, Sendable {
    public static let currentSchemaVersion = 1

    public var schemaVersion: Int
    public var global: Profile
    public var profiles: [Profile]

    public init(
        schemaVersion: Int = Config.currentSchemaVersion,
        global: Profile = Profile(name: "Default"),
        profiles: [Profile] = []
    ) {
        self.schemaVersion = schemaVersion
        self.global = global
        self.profiles = profiles
    }

    public static let `default` = Config()
}

public enum ConfigError: Error, Equatable {
    case unsupportedSchema(found: Int, supported: Int)
    case malformed(String)
}

// MARK: - Persistence

public enum ConfigStore {

    public static func encode(_ config: Config) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(config)
    }

    /// Decode and migrate. Never returns a config from a future schema version:
    /// silently dropping unknown fields is how user settings get destroyed.
    public static func decode(_ data: Data) throws -> Config {
        let decoder = JSONDecoder()

        let probe: SchemaProbe
        do {
            probe = try decoder.decode(SchemaProbe.self, from: data)
        } catch {
            throw ConfigError.malformed(String(describing: error))
        }

        guard probe.schemaVersion <= Config.currentSchemaVersion else {
            throw ConfigError.unsupportedSchema(
                found: probe.schemaVersion,
                supported: Config.currentSchemaVersion
            )
        }

        var config: Config
        do {
            config = try decoder.decode(Config.self, from: data)
        } catch {
            throw ConfigError.malformed(String(describing: error))
        }

        config = migrate(config)
        return sanitize(config)
    }

    /// Version bumps are applied in order, so a v0 file passes through every step.
    static func migrate(_ config: Config) -> Config {
        var result = config
        if result.schemaVersion < 1 {
            // v0 had no per-profile `feel`; the global feel was the only one.
            result.schemaVersion = 1
        }
        result.schemaVersion = Config.currentSchemaVersion
        return result
    }

    static func sanitize(_ config: Config) -> Config {
        var result = config
        result.global = sanitize(result.global)
        result.profiles = result.profiles.map(sanitize)
        return result
    }

    private static func sanitize(_ profile: Profile) -> Profile {
        var p = profile
        p.feel = p.feel?.sanitized()
        return p
    }

    private struct SchemaProbe: Decodable {
        var schemaVersion: Int
    }
}

// MARK: - Resolution

/// Picks the profile that applies to a given app + device pair.
///
/// Precedence: most specific match wins; ties break toward the profile declared
/// later in the file, so a user's newer override beats an older one.
public struct ProfileResolver {
    private let config: Config

    public init(config: Config) {
        self.config = config
    }

    public func resolve(bundleID: String, device: DeviceID?) -> Profile {
        var best: Profile?
        var bestScore = -1

        for profile in config.profiles {
            guard profile.app.matches(bundleID), profile.device.matches(device) else {
                continue
            }
            let score = profile.specificity
            if score >= bestScore {
                best = profile
                bestScore = score
            }
        }

        guard var resolved = best else {
            return config.global
        }
        // Inherit anything the matched profile leaves unset.
        if resolved.feel == nil {
            resolved.feel = config.global.feel
        }
        if resolved.bindings.isEmpty {
            resolved.bindings = config.global.bindings
        }
        return resolved
    }
}
