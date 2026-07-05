import Foundation

class SettingsManager {
    static let shared = SettingsManager()
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let highThreshold = "highThreshold"
        static let lowThreshold = "lowThreshold"
        static let repeatInterval = "repeatInterval"
        static let soundPath = "soundPath"
        static let isMuted = "isMuted"
        static let launchAtLogin = "launchAtLogin"
    }

    /// Percentage at/above which the "unplug charger" alarm fires while plugged in. Default 90.
    var highThreshold: Int {
        get { defaults.object(forKey: Keys.highThreshold) as? Int ?? 90 }
        set { defaults.set(newValue, forKey: Keys.highThreshold) }
    }

    /// Percentage at/below which the "plug in charger" alarm fires while on battery. Default 25.
    var lowThreshold: Int {
        get { defaults.object(forKey: Keys.lowThreshold) as? Int ?? 25 }
        set { defaults.set(newValue, forKey: Keys.lowThreshold) }
    }

    /// How often (seconds) an active alarm repeats until resolved. Default 30.
    var repeatInterval: Double {
        get { defaults.object(forKey: Keys.repeatInterval) as? Double ?? 30.0 }
        set { defaults.set(newValue, forKey: Keys.repeatInterval) }
    }

    /// Full path to a custom alarm sound file, or nil to use the system beep.
    var soundPath: String? {
        get { defaults.string(forKey: Keys.soundPath) }
        set { defaults.set(newValue, forKey: Keys.soundPath) }
    }

    var isMuted: Bool {
        get { defaults.bool(forKey: Keys.isMuted) }
        set { defaults.set(newValue, forKey: Keys.isMuted) }
    }

    var launchAtLogin: Bool {
        get { defaults.bool(forKey: Keys.launchAtLogin) }
        set { defaults.set(newValue, forKey: Keys.launchAtLogin) }
    }
}
