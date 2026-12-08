import AppKit
import NotesWidgetCore

/// Menu-bar item. Can be hidden; re-opening the app brings it back.
final class StatusItemController: NSObject, NSMenuDelegate {
    private let preferences: Preferences
    private var statusItem: NSStatusItem?
    var onEnabledChanged: (() -> Void)?

    init(preferences: Preferences) {
        self.preferences = preferences
    }

    var isShown: Bool { statusItem != nil }

    func show() {
        guard statusItem == nil else { return }
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let menu = NSMenu()
        menu.autoenablesItems = false   // keep explicit isEnabled states (Launch at Login)
        menu.delegate = self
        item.menu = menu
        statusItem = item
        updateIcon()
        preferences.hidesMenuBarIcon = false
    }

    /// Uses a warning glyph until Accessibility access is granted, since the bar cannot work without it.
    func updateIcon() {
        let granted = AccessibilityPermission.isGranted
        let symbol = granted ? "textformat" : "exclamationmark.triangle"
        statusItem?.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Notes Widget")
        statusItem?.button?.toolTip = granted ? "Notes Widget" : "Notes Widget needs Accessibility access"
    }

    func hide() {
        guard let item = statusItem else { return }
        NSStatusBar.system.removeStatusItem(item)
        statusItem = nil
        preferences.hidesMenuBarIcon = true
    }

    // MARK: - NSMenuDelegate

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let enabled = NSMenuItem(title: "Enabled", action: #selector(toggleEnabled), keyEquivalent: "")
        enabled.target = self
        enabled.state = preferences.isEnabled ? .on : .off
        menu.addItem(enabled)

        if !AccessibilityPermission.isGranted {
            let ax = NSMenuItem(title: "Grant Accessibility Access…", action: #selector(openAccessibility), keyEquivalent: "")
            ax.target = self
            ax.toolTip = "Notes Widget needs Accessibility access to see the selection in Notes."
            menu.addItem(ax)
        }

        menu.addItem(.separator())

        let login = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        login.target = self
        login.isEnabled = LaunchAtLogin.isAvailable
        login.state = LaunchAtLogin.isAvailable && LaunchAtLogin.isEnabled ? .on : .off
        if !LaunchAtLogin.isAvailable { login.toolTip = "Quit Notes Widget, then launch the app bundle with make run." }
        menu.addItem(login)

        let hide = NSMenuItem(title: "Hide Menu Bar Icon…", action: #selector(confirmHide), keyEquivalent: "")
        hide.target = self
        menu.addItem(hide)

        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit Notes Widget", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)
    }

    // MARK: - Actions

    @objc private func toggleEnabled() {
        preferences.isEnabled.toggle()
        onEnabledChanged?()
    }

    @objc private func openAccessibility() {
        AccessibilityPermission.openSystemSettings()
    }

    @objc private func toggleLaunchAtLogin() {
        LaunchAtLogin.isEnabled.toggle()
    }

    @objc private func confirmHide() {
        let alert = NSAlert()
        alert.messageText = "Hide the menu bar icon?"
        alert.informativeText = "The floating format bar keeps working. To show the icon again, open Notes Widget again (from Finder, Spotlight, or the terminal)."
        alert.addButton(withTitle: "Hide")
        alert.addButton(withTitle: "Cancel")
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            hide()
        }
    }
}
