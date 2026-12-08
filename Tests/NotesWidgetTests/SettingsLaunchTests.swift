import AppKit
import CoreServices
import XCTest
@testable import NotesWidget

final class SettingsLaunchTests: XCTestCase {
    func testOpeningAppShowsSettings() {
        XCTAssertTrue(AppDelegate.shouldShowSettings(onLaunch: openEvent()))
    }

    func testLoginLaunchRunsInBackground() {
        let event = openEvent()
        event.setParam(NSAppleEventDescriptor(enumCode: keyAELaunchedAsLogInItem), forKeyword: keyAEPropData)

        XCTAssertFalse(AppDelegate.shouldShowSettings(onLaunch: event))
    }

    func testLaunchWithoutAnOpenEventRunsInBackground() {
        XCTAssertFalse(AppDelegate.shouldShowSettings(onLaunch: nil))
    }

    private func openEvent() -> NSAppleEventDescriptor {
        NSAppleEventDescriptor(eventClass: kCoreEventClass, eventID: kAEOpenApplication,
                               targetDescriptor: nil, returnID: AEReturnID(kAutoGenerateReturnID),
                               transactionID: AETransactionID(kAnyTransactionID))
    }
}
