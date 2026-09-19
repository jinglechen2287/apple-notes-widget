import AppKit
import NotesWidgetCore

/// Reads the current text selection in Notes via Accessibility.
struct SelectionReader {
    let pid: pid_t

    func read() -> SelectionSnapshot? {
        let app = AXElement.application(pid: pid)
        guard let focused = app.elementAttribute(kAXFocusedUIElementAttribute),
              let range = focused.selectedTextRange else { return nil }

        let axBounds = focused.bounds(for: range)
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        let appKitBounds = axBounds.flatMap { rect -> CGRect? in
            // Notes returns a zero rect for ranges it cannot lay out (e.g. collapsed attachments).
            guard rect.width > 0 || rect.height > 0 else { return nil }
            return ScreenCoordinates.appKitRect(fromAXRect: rect, primaryScreenHeight: primaryHeight)
        }
        return SelectionSnapshot(length: range.length, bounds: appKitBounds)
    }
}
