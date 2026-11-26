//
//  InboxKeyRotationUITests.swift
//  BelloHubUITests
//

import XCTest

/// Privacy > Replace form key (docs/BREACH-PLAN.md section 4) against the in-memory fake server (`-uiOnline fake`):
/// asked once, then the booking form key Privacy shows is the new one.
@MainActor
final class InboxKeyRotationUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testReplacingTheFormKeyAsksOnceAndShowsTheNewKey() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiOnline", "fake"])
        app.openMoreRow("more.privacyRow")
        let keyRow = app.element("privacy.inboxKeyRow")
        XCTAssertTrue(keyRow.waitForExistence(timeout: 5), "no form key on Privacy")
        let keyBefore = keyRow.label

        let replaceRow = app.buttons["privacy.replaceInboxKeyRow"]
        XCTAssertTrue(app.scrollUntilExists(replaceRow), "no Replace form key row")
        app.bringIntoView(replaceRow)
        replaceRow.tap()
        // A confirmation dialog button reports itself twice (the action and its label), so take the first.
        let confirm = app.buttons["privacy.replaceInboxKeyConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 5), "the replacement was not asked first")
        confirm.tap()

        XCTAssertTrue(app.element("privacy.replaceInboxKeyDone").waitForExistence(timeout: 10), "no done line")
        XCTAssertFalse(app.element("privacy.replaceInboxKeyError").exists)
        XCTAssertTrue(waitUntil { keyRow.label != keyBefore }, "the form key Privacy shows did not change")
    }

    // MARK: - Helpers

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }
}
