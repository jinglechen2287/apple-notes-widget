import XCTest
@testable import NotesWidgetCore

final class BarVisibilityTests: XCTestCase {
    func testShowsWhenAllConditionsMet() {
        XCTAssertTrue(BarVisibility.shouldShow(notesFrontmost: true, selectionLength: 3, enabled: true, hasBounds: true))
    }

    func testHiddenWhenNotesNotFrontmost() {
        XCTAssertFalse(BarVisibility.shouldShow(notesFrontmost: false, selectionLength: 3, enabled: true, hasBounds: true))
    }

    func testHiddenWhenSelectionEmpty() {
        XCTAssertFalse(BarVisibility.shouldShow(notesFrontmost: true, selectionLength: 0, enabled: true, hasBounds: true))
    }

    func testHiddenWhenDisabled() {
        XCTAssertFalse(BarVisibility.shouldShow(notesFrontmost: true, selectionLength: 3, enabled: false, hasBounds: true))
    }

    func testHiddenWhenNoBounds() {
        XCTAssertFalse(BarVisibility.shouldShow(notesFrontmost: true, selectionLength: 3, enabled: true, hasBounds: false))
    }
}
