//
//  ClientArchiveToastUITests.swift
//  BelloHubUITests
//

import XCTest

/// Archiving a client (docs/plans/toasts.md 2.4, C09): the edit screen goes back to the list with an "Archived" toast
/// whose Undo puts the client back in it. `-uiToastHold` keeps the toast up long enough to reach its button.
@MainActor
final class ClientArchiveToastUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testArchiveSaysArchivedAndUndoPutsTheClientBack() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiToastHold"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 10), "Home did not open")
        app.openClientsTab()
        let row = app.clientRows.firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5), "no clients")
        let rowID = row.identifier
        row.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitForExistence(timeout: 5))
        app.tapButton("clientProfile.editAction")
        app.scrollToAndTap("clientEdit.archiveRow")
        app.tapButton("clientEdit.archiveConfirmButton")

        let toast = app.staticTexts["toast.message.done"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5), "Archive said nothing")
        XCTAssertTrue(app.waitUntilGone(app.descendants(matching: .any)[rowID]), "the client stayed in the list")

        app.tapButton("toast.action")
        // Undo answers with its own done toast ("Restored", FeedbackKind.undone), so the Undo button goes, not the pill.
        XCTAssertTrue(app.waitUntilGone(app.buttons["toast.action"]), "Undo stayed on the toast")
        XCTAssertTrue(
            app.descendants(matching: .any)[rowID].waitForExistence(timeout: 5), "Undo did not put the client back"
        )
    }
}
