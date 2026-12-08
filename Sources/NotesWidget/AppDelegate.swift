import AppKit
import CoreServices
import NotesWidgetCore

enum SettingsAction {
    case showSettings
    case setEnabled(Bool)
    case setLaunchAtLogin(Bool)
    case setMenuBarIconVisible(Bool)
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let preferences = Preferences()
    private lazy var statusItem = StatusItemController(preferences: preferences) { [weak self] action in
        self?.apply(action)
    }
    private lazy var formatBar = FormatBarController(preferences: preferences)
    private var settingsWindow: SettingsWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let showSettings = Self.shouldShowSettings(onLaunch: NSAppleEventManager.shared().currentAppleEvent)
        AccessibilityPermission.requestIfNeeded()
        if !preferences.hidesMenuBarIcon {
            statusItem.show()
        }
        formatBar.onTrustChanged = { [weak self] _ in
            self?.statusItem.updateIcon()
            self?.settingsWindow?.refresh()
        }
        formatBar.start()
        if showSettings { apply(.showSettings) }
    }

    static func shouldShowSettings(onLaunch event: NSAppleEventDescriptor?) -> Bool {
        guard let event, event.eventClass == kCoreEventClass, event.eventID == kAEOpenApplication else {
            return false
        }
        return event.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue != keyAELaunchedAsLogInItem
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        apply(.showSettings)
        return false
    }

    func applicationWillTerminate(_ notification: Notification) {
        formatBar.stop()
    }

    private func apply(_ action: SettingsAction) {
        switch action {
        case .showSettings:
            if settingsWindow == nil {
                settingsWindow = SettingsWindowController(preferences: preferences) { [weak self] action in
                    self?.apply(action)
                }
            }
            settingsWindow?.present()
            return
        case .setEnabled(let enabled):
            preferences.isEnabled = enabled
            formatBar.refreshNow()
        case .setLaunchAtLogin(let enabled):
            LaunchAtLogin.isEnabled = enabled
        case .setMenuBarIconVisible(let visible):
            preferences.hidesMenuBarIcon = !visible
            if visible { statusItem.show() } else { statusItem.hide() }
        }
        settingsWindow?.refresh()
    }
}
