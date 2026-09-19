import AppKit
import ApplicationServices
import NotesWidgetCore

/// Sends a formatting command to Notes without activating this app.
struct CommandDispatcher {
    let pid: pid_t

    func perform(_ action: FormatAction) {
        switch action.trigger {
        case .shortcut(let key, let modifiers):
            postShortcut(key: key, modifiers: modifiers)
        case .menuItem(let path):
            pressMenuItem(path: path)
        }
    }

    private func postShortcut(key: UInt16, modifiers: KeyModifiers) {
        var flags: CGEventFlags = []
        if modifiers.contains(.command) { flags.insert(.maskCommand) }
        if modifiers.contains(.shift) { flags.insert(.maskShift) }

        let source = CGEventSource(stateID: .combinedSessionState)
        guard let down = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: false) else { return }
        down.flags = flags
        up.flags = flags
        down.postToPid(pid)
        up.postToPid(pid)
    }

    /// Walks the menu bar by titles, e.g. ["Format", "Font", "Strikethrough"], and presses the leaf item.
    @discardableResult
    private func pressMenuItem(path: [String]) -> Bool {
        let app = AXElement.application(pid: pid)
        guard var current = app.elementAttribute(kAXMenuBarAttribute) else { return false }
        for (index, title) in path.enumerated() {
            guard let item = current.children().first(where: { $0.title == title }) else { return false }
            if index == path.count - 1 { return item.press() }
            // A menu item's child is the AXMenu that holds its entries.
            guard let submenu = item.children().first else { return false }
            current = submenu
        }
        return false
    }
}
