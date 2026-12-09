//
//  MailboxAlertsUITests.swift
//  BelloHubUITests
//

import XCTest

/// "From your clients" in Alerts (docs/06 section 3.5) against the in-memory inbox server (`-uiInbox fixtures`): the
/// sealed health form of the fixtures is opened on the simulator and imported into Helena's record, the card says so,
/// and "Got it" clears it. P6 (F12): an answer to one of her forms waits under "Answers to review" until she opens it.
@MainActor
final class MailboxAlertsUITests: XCTestCase {
    /// `UITestInboxFixtures.intakeItemID`.
    private static let intakeItemID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000001"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testImportedHealthFormIsAnnouncedAndCleared() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiInbox", "fixtures"])
        app.openAlertsTab()
        let card = app.element("alerts.mailbox.imported.\(Self.intakeItemID)")
        XCTAssertTrue(card.waitToExist(timeout: 30), "the sealed form was not imported")

        let done = app.buttons["alerts.mailbox.imported.\(Self.intakeItemID).action"]
        app.bringIntoView(done)
        done.tap()

        XCTAssertTrue(card.waitToVanish(timeout: 5), "the card stayed")
    }

    func testAnAnswerToReviewOpensItsReviewAndLeavesOnceOpened() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiFormAnswers"]
        )
        app.openAlertsTab()
        // `FormReviewUITestSeeding.newAnswerID`.
        let row = app.element("alerts.answers.C0FFEE00-0000-4000-8000-00000000F101")
        XCTAssertTrue(row.waitToExist(timeout: 15), "the new answer is not under Answers to review")
        app.bringIntoView(row)
        row.tap()
        XCTAssertTrue(app.element("formReview.header").waitToExist(timeout: 10), "the row did not open the review")
        app.goBack()
        XCTAssertTrue(row.waitToVanish(timeout: 10), "opening it did not take it out of Answers to review")
    }
}
