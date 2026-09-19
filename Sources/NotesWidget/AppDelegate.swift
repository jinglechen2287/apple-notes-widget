import AppKit
import NotesWidgetCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let preferences = Preferences()
    private lazy var statusItem = StatusItemController(preferences: preferences)
    private lazy var formatBar = FormatBarController(preferences: preferences)

    func applicationDidFinishLaunching(_ notification: Notification) {
        AccessibilityPermission.requestIfNeeded()
        if !preferences.hidesMenuBarIcon {
            statusItem.show()
        }
        statusItem.onEnabledChanged = { [weak self] in self?.formatBar.refreshNow() }
        formatBar.onTrustChanged = { [weak self] _ in self?.statusItem.updateIcon() }
        formatBar.start()
    }

    /// Launching the app while it is already running (Finder, Spotlight, `open`) restores a hidden icon.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        statusItem.show()
        return false
    }

    func applicationWillTerminate(_ notification: Notification) {
        formatBar.stop()
    }
}
