import AppKit
import NotesWidgetCore

final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    private static let width: CGFloat = 300
    private let preferences: Preferences
    private let onAction: (SettingsAction) -> Void
    private let enabled = NSButton(checkboxWithTitle: "Enabled", target: nil, action: nil)
    private let launchAtLogin = NSButton(checkboxWithTitle: "Launch at Login", target: nil, action: nil)
    private let showMenuBarIcon = NSButton(checkboxWithTitle: "Show Menu Bar Icon", target: nil, action: nil)
    private let accessibility = NSButton(title: "Open Accessibility Settings…", target: nil, action: nil)

    init(preferences: Preferences, onAction: @escaping (SettingsAction) -> Void) {
        self.preferences = preferences
        self.onAction = onAction
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: Self.width, height: 180),
                              styleMask: [.titled, .closable], backing: .buffered, defer: false)
        super.init(window: window)

        window.title = "Notes Widget Settings"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.contentView = makeContent()
        refresh()
        window.center()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func present() {
        refresh()
        NSApp.activate()
        showWindow(nil)
    }

    func windowDidBecomeKey(_ notification: Notification) { refresh() }

    func refresh() {
        enabled.state = preferences.isEnabled ? .on : .off
        launchAtLogin.isEnabled = LaunchAtLogin.isAvailable
        launchAtLogin.state = LaunchAtLogin.isAvailable && LaunchAtLogin.isEnabled ? .on : .off
        showMenuBarIcon.state = preferences.hidesMenuBarIcon ? .off : .on
        accessibility.isHidden = AccessibilityPermission.isGranted

        guard let window, let content = window.contentView else { return }
        let size = NSSize(width: Self.width, height: content.fittingSize.height)
        if size != content.frame.size { window.setContentSize(size) }
    }

    private func makeContent() -> NSView {
        enabled.target = self
        enabled.action = #selector(setEnabled(_:))
        launchAtLogin.target = self
        launchAtLogin.action = #selector(setLaunchAtLogin(_:))
        showMenuBarIcon.target = self
        showMenuBarIcon.action = #selector(setMenuBarIconVisible(_:))
        accessibility.target = self
        accessibility.action = #selector(openAccessibilitySettings)

        let quit = NSButton(title: "Quit Notes Widget", target: NSApp, action: #selector(NSApplication.terminate(_:)))
        let done = NSButton(title: "Done", target: self, action: #selector(closeSettings))
        done.keyEquivalent = "\r"
        quit.setContentHuggingPriority(.required, for: .horizontal)
        done.setContentHuggingPriority(.required, for: .horizontal)
        let buttons = NSStackView(views: [quit, NSView(), done])
        buttons.spacing = 8

        let separator = NSBox()
        separator.boxType = .separator
        let column = NSStackView(views: [enabled, launchAtLogin, showMenuBarIcon, accessibility, separator, buttons])
        column.orientation = .vertical
        column.alignment = .leading
        column.spacing = 12
        column.edgeInsets = NSEdgeInsets(top: 18, left: 20, bottom: 18, right: 20)

        NSLayoutConstraint.activate([
            column.widthAnchor.constraint(equalToConstant: Self.width),
            separator.heightAnchor.constraint(equalToConstant: 1),
            separator.widthAnchor.constraint(equalTo: column.widthAnchor, constant: -40),
            buttons.widthAnchor.constraint(equalTo: separator.widthAnchor),
        ])
        return column
    }

    @objc private func setEnabled(_ sender: NSButton) { onAction(.setEnabled(sender.state == .on)) }

    @objc private func setLaunchAtLogin(_ sender: NSButton) { onAction(.setLaunchAtLogin(sender.state == .on)) }

    @objc private func setMenuBarIconVisible(_ sender: NSButton) { onAction(.setMenuBarIconVisible(sender.state == .on)) }

    @objc private func openAccessibilitySettings() { AccessibilityPermission.openSystemSettings() }

    @objc private func closeSettings() { close() }
}
