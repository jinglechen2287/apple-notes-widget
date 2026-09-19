import Foundation

/// Virtual key codes (ANSI layout) for the shortcuts Notes binds. Kept AppKit/Carbon-free so Core stays testable.
public enum KeyCode {
    public static let b: UInt16 = 11
    public static let h: UInt16 = 4
    public static let i: UInt16 = 34
    public static let j: UInt16 = 38
    public static let k: UInt16 = 40
    public static let l: UInt16 = 37
    public static let m: UInt16 = 46
    public static let t: UInt16 = 17
    public static let u: UInt16 = 32
    public static let seven: UInt16 = 26
    public static let nine: UInt16 = 25
}

public struct KeyModifiers: OptionSet, Hashable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    public static let command = KeyModifiers(rawValue: 1 << 0)
    public static let shift = KeyModifiers(rawValue: 1 << 1)
}

/// A formatting command the bar can send to Notes.
public enum FormatAction: CaseIterable, Hashable {
    case bold, italic, underline, strikethrough
    case title, heading, subheading, body, monostyled
    case bulletedList, numberedList, checklist
    case addLink

    /// How the action is delivered to Notes: its keyboard shortcut, or a Format-menu path when Notes has no shortcut.
    public enum Trigger: Hashable {
        case shortcut(key: UInt16, modifiers: KeyModifiers)
        case menuItem(path: [String])
    }

    /// Menu title as shown in Notes.
    public var title: String {
        switch self {
        case .bold: return "Bold"
        case .italic: return "Italic"
        case .underline: return "Underline"
        case .strikethrough: return "Strikethrough"
        case .title: return "Title"
        case .heading: return "Heading"
        case .subheading: return "Subheading"
        case .body: return "Body"
        case .monostyled: return "Monostyled"
        case .bulletedList: return "Bulleted List"
        case .numberedList: return "Numbered List"
        case .checklist: return "Checklist"
        case .addLink: return "Add Link"
        }
    }

    /// SF Symbol used on the bar button.
    public var symbolName: String {
        switch self {
        case .bold: return "bold"
        case .italic: return "italic"
        case .underline: return "underline"
        case .strikethrough: return "strikethrough"
        case .title, .heading, .subheading, .body, .monostyled: return "textformat"
        case .bulletedList: return "list.bullet"
        case .numberedList: return "list.number"
        case .checklist: return "checklist"
        case .addLink: return "link"
        }
    }

    // Verified against Notes' Format / Font / Edit menus on macOS 15.
    public var trigger: Trigger {
        switch self {
        case .bold: return .shortcut(key: KeyCode.b, modifiers: [.command])
        case .italic: return .shortcut(key: KeyCode.i, modifiers: [.command])
        case .underline: return .shortcut(key: KeyCode.u, modifiers: [.command])
        case .strikethrough: return .menuItem(path: ["Format", "Font", "Strikethrough"])
        case .title: return .shortcut(key: KeyCode.t, modifiers: [.command, .shift])
        case .heading: return .shortcut(key: KeyCode.h, modifiers: [.command, .shift])
        case .subheading: return .shortcut(key: KeyCode.j, modifiers: [.command, .shift])
        case .body: return .shortcut(key: KeyCode.b, modifiers: [.command, .shift])
        case .monostyled: return .shortcut(key: KeyCode.m, modifiers: [.command, .shift])
        case .bulletedList: return .shortcut(key: KeyCode.seven, modifiers: [.command, .shift])
        case .numberedList: return .shortcut(key: KeyCode.nine, modifiers: [.command, .shift])
        case .checklist: return .shortcut(key: KeyCode.l, modifiers: [.command, .shift])
        case .addLink: return .shortcut(key: KeyCode.k, modifiers: [.command])
        }
    }

    /// Human-readable shortcut, e.g. "⇧⌘L". Nil when the action has no shortcut.
    public var shortcutDescription: String? {
        guard case .shortcut(let key, let modifiers) = trigger else { return nil }
        let keyName: String
        switch key {
        case KeyCode.b: keyName = "B"
        case KeyCode.h: keyName = "H"
        case KeyCode.i: keyName = "I"
        case KeyCode.j: keyName = "J"
        case KeyCode.k: keyName = "K"
        case KeyCode.l: keyName = "L"
        case KeyCode.m: keyName = "M"
        case KeyCode.t: keyName = "T"
        case KeyCode.u: keyName = "U"
        case KeyCode.seven: keyName = "7"
        case KeyCode.nine: keyName = "9"
        default: keyName = "?"
        }
        var prefix = ""
        if modifiers.contains(.shift) { prefix += "⇧" }
        if modifiers.contains(.command) { prefix += "⌘" }
        return prefix + keyName
    }

    public var tooltip: String {
        guard let shortcut = shortcutDescription else { return title }
        return "\(title) \(shortcut)"
    }
}

/// Bar contents, grouped so the view can insert separators between groups.
public enum BarItem: Hashable {
    case button(FormatAction)
    case paragraphStyleMenu([FormatAction])
}

public enum BarLayout {
    public static let paragraphStyles: [FormatAction] = [.title, .heading, .subheading, .body, .monostyled]

    public static let groups: [[BarItem]] = [
        [.button(.bold), .button(.italic), .button(.underline), .button(.strikethrough)],
        [.paragraphStyleMenu(paragraphStyles)],
        [.button(.bulletedList), .button(.numberedList), .button(.checklist)],
        [.button(.addLink)],
    ]
}
