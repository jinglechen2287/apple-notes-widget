import XCTest
@testable import NotesWidgetCore

final class FormatActionTests: XCTestCase {
    func testEveryActionHasTitleSymbolAndTrigger() {
        for action in FormatAction.allCases {
            XCTAssertFalse(action.title.isEmpty, "\(action) has no title")
            XCTAssertFalse(action.symbolName.isEmpty, "\(action) has no symbol")
            switch action.trigger {
            case .shortcut(let key, _):
                XCTAssertGreaterThan(key, 0)
            case .menuItem(let path):
                XCTAssertGreaterThanOrEqual(path.count, 2, "\(action) menu path too short")
            }
        }
    }

    func testShortcutsMatchNotesMenus() {
        XCTAssertEqual(FormatAction.bold.trigger, .shortcut(key: KeyCode.b, modifiers: [.command]))
        XCTAssertEqual(FormatAction.italic.trigger, .shortcut(key: KeyCode.i, modifiers: [.command]))
        XCTAssertEqual(FormatAction.underline.trigger, .shortcut(key: KeyCode.u, modifiers: [.command]))
        XCTAssertEqual(FormatAction.strikethrough.trigger, .menuItem(path: ["Format", "Font", "Strikethrough"]))
        XCTAssertEqual(FormatAction.title.trigger, .shortcut(key: KeyCode.t, modifiers: [.command, .shift]))
        XCTAssertEqual(FormatAction.heading.trigger, .shortcut(key: KeyCode.h, modifiers: [.command, .shift]))
        XCTAssertEqual(FormatAction.subheading.trigger, .shortcut(key: KeyCode.j, modifiers: [.command, .shift]))
        XCTAssertEqual(FormatAction.body.trigger, .shortcut(key: KeyCode.b, modifiers: [.command, .shift]))
        XCTAssertEqual(FormatAction.monostyled.trigger, .shortcut(key: KeyCode.m, modifiers: [.command, .shift]))
        XCTAssertEqual(FormatAction.bulletedList.trigger, .shortcut(key: KeyCode.seven, modifiers: [.command, .shift]))
        XCTAssertEqual(FormatAction.numberedList.trigger, .shortcut(key: KeyCode.nine, modifiers: [.command, .shift]))
        XCTAssertEqual(FormatAction.checklist.trigger, .shortcut(key: KeyCode.l, modifiers: [.command, .shift]))
        XCTAssertEqual(FormatAction.addLink.trigger, .shortcut(key: KeyCode.k, modifiers: [.command]))
    }

    func testNoTwoActionsShareAShortcut() {
        var seen: [FormatAction.Trigger: FormatAction] = [:]
        for action in FormatAction.allCases {
            if let other = seen[action.trigger] {
                XCTFail("\(action) and \(other) share \(action.trigger)")
            }
            seen[action.trigger] = action
        }
    }

    func testTooltipIncludesShortcutWhenPresent() {
        XCTAssertEqual(FormatAction.bold.tooltip, "Bold ⌘B")
        XCTAssertEqual(FormatAction.checklist.tooltip, "Checklist ⇧⌘L")
        XCTAssertEqual(FormatAction.strikethrough.tooltip, "Strikethrough")
    }

    func testBarLayoutGroupsMatchDesign() {
        let groups = BarLayout.groups
        XCTAssertEqual(groups.count, 4)
        XCTAssertEqual(groups[0], [.button(.bold), .button(.italic), .button(.underline), .button(.strikethrough)])
        XCTAssertEqual(groups[1], [.paragraphStyleMenu([.title, .heading, .subheading, .body, .monostyled])])
        XCTAssertEqual(groups[2], [.button(.bulletedList), .button(.numberedList), .button(.checklist)])
        XCTAssertEqual(groups[3], [.button(.addLink)])
    }
}
