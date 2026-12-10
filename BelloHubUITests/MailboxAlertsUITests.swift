//
//  MailboxAlertsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Alerts against the in-memory inbox server (`-uiInbox fixtures`): the sealed health form of the fixtures is opened on
/// the simulator and imported into Helena's record, and waits under "Answers to review" (P6, F12) until she opens its
/// answers; an answer to one of her forms waits there too until she opens its review, and a consent signed by link
/// until she opens its signed copy (D231).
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
        let row = app.element("alerts.answers.health.\(Self.intakeItemID)")
        XCTAssertTrue(row.waitToExist(timeout: 30), "the sealed form was not imported")
        XCTAssertFalse(app.element("alerts.mailbox.imported.\(Self.intakeItemID)").exists, "said twice")

        app.bringIntoView(row)
        row.tap()
        XCTAssertTrue(app.element("healthAnswer.header").waitToExist(timeout: 10), "her answers did not open (D173)")
        app.goBack()

        XCTAssertTrue(row.waitToVanish(timeout: 10), "opening it did not clear it")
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

    func testAConsentSignedByLinkOpensItsSignedCopyAndLeavesOnceOpened() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clientWithHealth", "-uiConsentByLink"])
        app.openAlertsTab()
        // `ConsentByLinkUITestSeeding.signedConsentID` (D231).
        let row = app.element("alerts.answers.consent.C0FFEE00-0000-4000-8000-0000000C0002")
        XCTAssertTrue(row.waitToExist(timeout: 15), "the signed consent is not under Answers to review")
        app.bringIntoView(row)
        row.tap()
        XCTAssertTrue(app.element("consentCopy.pdf").waitToExist(timeout: 15), "the row did not open the signed copy")
        app.goBack()
        XCTAssertTrue(row.waitToVanish(timeout: 10), "opening it did not take it out of Answers to review")
    }
}
