import Foundation
import GlideCore

enum ConfigLoader {

    static var directory: URL {
        FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Glide", isDirectory: true)
    }

    static var configURL: URL {
        directory.appendingPathComponent("config.json")
    }

    /// Loads `~/Library/Application Support/Glide/config.json`.
    /// Missing file = defaults (scroll only). Invalid file = defaults + a log line,
    /// never a crash on launch.
    static func load() -> Config {
        guard FileManager.default.fileExists(atPath: configURL.path) else {
            return .default
        }
        do {
            let data = try Data(contentsOf: configURL)
            return try ConfigStore.decode(data)
        } catch {
            NSLog("Glide: ignoring config at \(configURL.path): \(error)")
            return .default
        }
    }

    /// Writes the current config if no file exists yet, so testers have something
    /// to edit.
    static func writeSampleIfMissing() {
        guard !FileManager.default.fileExists(atPath: configURL.path) else { return }
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let data = try ConfigStore.encode(.default)
            try data.write(to: configURL)
        } catch {
            NSLog("Glide: could not write sample config: \(error)")
        }
    }

    /// Persists `config` to `config.json` atomically. Returns false and logs on
    /// failure; callers still apply the config in memory so the UI stays live.
    @discardableResult
    static func save(_ config: Config) -> Bool {
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let data = try ConfigStore.encode(config)
            try data.write(to: configURL, options: .atomic)
            return true
        } catch {
            NSLog("Glide: could not save config to \(configURL.path): \(error)")
            return false
        }
    }
}
