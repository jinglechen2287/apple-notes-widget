import XCTest
@testable import NotesWidgetCore

final class PreferencesTests: XCTestCase {
    private var suite: String!
    private var defaults: UserDefaults!

    override func setUp() {
        suite = "NotesWidgetTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
    }

    func testDefaults() {
        let prefs = Preferences(defaults: defaults)
        XCTAssertTrue(prefs.isEnabled)
        XCTAssertFalse(prefs.hidesMenuBarIcon)
    }

    func testPersistsValues() {
        let prefs = Preferences(defaults: defaults)
        prefs.isEnabled = false
        prefs.hidesMenuBarIcon = true
        let reloaded = Preferences(defaults: defaults)
        XCTAssertFalse(reloaded.isEnabled)
        XCTAssertTrue(reloaded.hidesMenuBarIcon)
    }
}
