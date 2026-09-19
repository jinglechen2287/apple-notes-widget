import Foundation

public final class Preferences {
    private enum Key {
        static let enabled = "enabled"
        static let hidesMenuBarIcon = "hidesMenuBarIcon"
    }

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [Key.enabled: true, Key.hidesMenuBarIcon: false])
    }

    public var isEnabled: Bool {
        get { defaults.bool(forKey: Key.enabled) }
        set { defaults.set(newValue, forKey: Key.enabled) }
    }

    public var hidesMenuBarIcon: Bool {
        get { defaults.bool(forKey: Key.hidesMenuBarIcon) }
        set { defaults.set(newValue, forKey: Key.hidesMenuBarIcon) }
    }
}
