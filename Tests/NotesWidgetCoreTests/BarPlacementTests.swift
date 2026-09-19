import XCTest
@testable import NotesWidgetCore

final class BarPlacementTests: XCTestCase {
    // AppKit coordinates: y grows upward.
    let screen = CGRect(x: 0, y: 0, width: 1440, height: 900)
    let barSize = CGSize(width: 300, height: 36)

    func testPlacesAboveAndCentredByDefault() {
        let selection = CGRect(x: 500, y: 400, width: 200, height: 18)
        let placement = BarPlacement.frame(barSize: barSize, selection: selection, visibleScreen: screen, gap: 6)
        XCTAssertEqual(placement.edge, .above)
        XCTAssertEqual(placement.frame.midX, selection.midX)
        XCTAssertEqual(placement.frame.minY, selection.maxY + 6)
        XCTAssertEqual(placement.frame.size, barSize)
    }

    func testFlipsBelowWhenNoRoomAbove() {
        let selection = CGRect(x: 500, y: 870, width: 200, height: 18)
        let placement = BarPlacement.frame(barSize: barSize, selection: selection, visibleScreen: screen, gap: 6)
        XCTAssertEqual(placement.edge, .below)
        XCTAssertEqual(placement.frame.maxY, selection.minY - 6)
    }

    func testClampsToLeftEdge() {
        let selection = CGRect(x: 0, y: 400, width: 40, height: 18)
        let placement = BarPlacement.frame(barSize: barSize, selection: selection, visibleScreen: screen, gap: 6)
        XCTAssertEqual(placement.frame.minX, screen.minX + BarPlacement.screenMargin)
    }

    func testClampsToRightEdge() {
        let selection = CGRect(x: 1420, y: 400, width: 10, height: 18)
        let placement = BarPlacement.frame(barSize: barSize, selection: selection, visibleScreen: screen, gap: 6)
        XCTAssertEqual(placement.frame.maxX, screen.maxX - BarPlacement.screenMargin)
    }

    func testRespectsVisibleScreenOriginOnSecondaryDisplay() {
        let secondary = CGRect(x: -1920, y: 100, width: 1920, height: 1080)
        let selection = CGRect(x: -1900, y: 1170, width: 100, height: 18) // near top of secondary
        let placement = BarPlacement.frame(barSize: barSize, selection: selection, visibleScreen: secondary, gap: 6)
        XCTAssertEqual(placement.edge, .below)
        XCTAssertGreaterThanOrEqual(placement.frame.minX, secondary.minX)
    }
}

extension BarPlacementTests {
    func testStaysOnScreenWhenSelectionFillsTheScreen() {
        let selection = CGRect(x: 100, y: 0, width: 400, height: 900)
        let placement = BarPlacement.frame(barSize: barSize, selection: selection, visibleScreen: screen, gap: 6)
        XCTAssertGreaterThanOrEqual(placement.frame.minY, screen.minY + BarPlacement.screenMargin)
        XCTAssertLessThanOrEqual(placement.frame.maxY, screen.maxY - BarPlacement.screenMargin)
    }
}
