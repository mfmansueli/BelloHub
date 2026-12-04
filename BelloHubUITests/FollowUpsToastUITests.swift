//
//  FollowUpsToastUITests.swift
//  BelloHubUITests
//

import XCTest

/// The follow-up queue's toasts (docs/plans/toasts.md 2.4, C29): Later moves the suggestion aside with a toast whose
/// Undo brings it back. `-uiToastHold` keeps the toast up long enough to reach its button.
@MainActor
final class FollowUpsToastUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testLaterSaysSetAsideAndUndoBringsTheSuggestionBack() throws {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiToastHold"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "Home did not open")
        app.scrollToAndTap(prefix: "home.reachOut.open")
        XCTAssertTrue(app.element("followUps.screen").waitToExist(timeout: 5), "the queue did not open")

        // A reminder's menu and an unfinished visit's have no Later: the first menu that can set a row aside.
        let menu = app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier BEGINSWITH 'followUps.menu.' AND NOT identifier BEGINSWITH 'followUps.menu.reminder:'"
                + " AND NOT identifier BEGINSWITH 'followUps.menu.visit:'"
        )).firstMatch
        try XCTSkipUnless(menu.waitToExist(timeout: 5), "the seed has no suggestion that can be set aside")
        let occurrence = String(menu.identifier.dropFirst("followUps.menu.".count))
        app.bringIntoView(menu)
        menu.tap()
        app.tapButton("followUps.later.\(occurrence)")

        let toast = app.staticTexts["toast.message.done"]
        XCTAssertTrue(toast.waitToExist(timeout: 5), "Later said nothing")
        XCTAssertTrue(app.waitUntilGone(app.element("followUps.menu.\(occurrence)")), "the row stayed in the list")

        app.tapButton("toast.action")
        XCTAssertTrue(app.waitUntilGone(toast), "Undo left the toast up")
        XCTAssertTrue(
            app.element("followUps.menu.\(occurrence)").waitToExist(timeout: 5), "Undo did not bring it back"
        )
    }
}
