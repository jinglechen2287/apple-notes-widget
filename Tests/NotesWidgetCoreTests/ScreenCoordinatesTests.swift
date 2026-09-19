import XCTest
@testable import NotesWidgetCore

final class ScreenCoordinatesTests: XCTestCase {
    func testFlipsYUsingPrimaryScreenHeight() {
        // AX: origin top-left. A 100x20 rect whose top edge is 50pt below the top of a 900pt screen.
        let ax = CGRect(x: 10, y: 50, width: 100, height: 20)
        let appKit = ScreenCoordinates.appKitRect(fromAXRect: ax, primaryScreenHeight: 900)
        XCTAssertEqual(appKit, CGRect(x: 10, y: 830, width: 100, height: 20))
    }

    func testRoundTripsToAX() {
        let ax = CGRect(x: 0, y: 0, width: 50, height: 50)
        let appKit = ScreenCoordinates.appKitRect(fromAXRect: ax, primaryScreenHeight: 500)
        XCTAssertEqual(ScreenCoordinates.axRect(fromAppKitRect: appKit, primaryScreenHeight: 500), ax)
    }
}
