import XCTest
@testable import NotesWidgetCore

final class BarStateTests: XCTestCase {
    let bounds = CGRect(x: 100, y: 200, width: 120, height: 18)
    var selection: SelectionSnapshot { SelectionSnapshot(length: 5, bounds: bounds) }

    func testShowsWithStableSelectionAndMouseUp() {
        let decision = BarState.decide(enabled: true, notesFrontmost: true, mouseButtonDown: false, selection: selection)
        XCTAssertEqual(decision, .show(bounds))
    }

    func testHidesWhileMouseButtonIsDown() {
        let decision = BarState.decide(enabled: true, notesFrontmost: true, mouseButtonDown: true, selection: selection)
        XCTAssertEqual(decision, .hide)
    }

    func testHidesWhenNoSelectionReadable() {
        XCTAssertEqual(BarState.decide(enabled: true, notesFrontmost: true, mouseButtonDown: false, selection: nil), .hide)
    }

    func testHidesWhenSelectionCollapsed() {
        let collapsed = SelectionSnapshot(length: 0, bounds: bounds)
        XCTAssertEqual(BarState.decide(enabled: true, notesFrontmost: true, mouseButtonDown: false, selection: collapsed), .hide)
    }

    func testHidesWhenBoundsMissing() {
        let noBounds = SelectionSnapshot(length: 5, bounds: nil)
        XCTAssertEqual(BarState.decide(enabled: true, notesFrontmost: true, mouseButtonDown: false, selection: noBounds), .hide)
    }

    func testHidesWhenDisabledOrNotesNotFrontmost() {
        XCTAssertEqual(BarState.decide(enabled: false, notesFrontmost: true, mouseButtonDown: false, selection: selection), .hide)
        XCTAssertEqual(BarState.decide(enabled: true, notesFrontmost: false, mouseButtonDown: false, selection: selection), .hide)
    }

    func testSnapshotEqualityIgnoresSubpixelJitter() {
        let a = SelectionSnapshot(length: 5, bounds: CGRect(x: 100.2, y: 200.4, width: 120.1, height: 18))
        let b = SelectionSnapshot(length: 5, bounds: CGRect(x: 100.4, y: 200.1, width: 120.3, height: 18))
        XCTAssertEqual(a, b)
        let c = SelectionSnapshot(length: 5, bounds: CGRect(x: 103, y: 200, width: 120, height: 18))
        XCTAssertNotEqual(a, c)
    }
}
