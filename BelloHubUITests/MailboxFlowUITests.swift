//
//  MailboxFlowUITests.swift
//  BelloHubUITests
//

import XCTest

/// What clients send reaches its purpose (flow-mailbox), against the in-memory inbox server (`-uiInbox mailbox`):
/// Helena's check-in reporting a reaction names her and leads to the reaction note, its alert opens the card, her
/// health form opens her answers, Camila's deletion request leads to the export, the deletion and, once the server
/// confirmed it, to telling her (JOURNEY-01, D74), a deletion the server refuses offers Try again before Tell
/// (`-uiInbox mailboxRefusesDeletion`, D74), and a form no booking matches goes into the record she chooses.
@MainActor
final class MailboxFlowUITests: XCTestCase {
    /// The ids of `UITestInboxFixtures`.
    private static let intakeID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000001"
    private static let checkinID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000002"
    private static let deletionID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000003"
    private static let unmatchedID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000004"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAReactionCheckinNamesHerAndLeadsToTheReactionNote() {
        let app = launch()
        app.openAlertsTab()
        let card = app.element("alerts.mailbox.\(Self.checkinID)")
        XCTAssertTrue(card.waitForExistence(timeout: 30), "the check-in did not arrive")
        let logReaction = app.buttons["alerts.mailbox.\(Self.checkinID).logReaction"]
        XCTAssertTrue(logReaction.waitForExistence(timeout: 15), "the check-in was not matched to Helena's visit")
        XCTAssertTrue(card.label.contains("Helena"), "the card does not say whose it is")
        XCTAssertTrue(app.buttons["alerts.mailbox.\(Self.checkinID).bookCheck"].exists)

        app.bringIntoView(logReaction)
        logReaction.tap()

        XCTAssertTrue(app.element("incident.form").waitForExistence(timeout: 10), "the reaction note did not open")
    }

    func testTheCheckinAlertOpensItsCard() {
        let app = launch(extra: ["-uiNotificationTap", "checkIn"])

        XCTAssertTrue(
            app.element("alerts.mailbox.\(Self.checkinID)").waitForExistence(timeout: 30), "the card did not open"
        )
    }

    func testHerHealthFormOpensHerAnswers() {
        let app = launch()
        app.openAlertsTab()
        let open = app.element("alerts.mailbox.imported.\(Self.intakeID).open")
        XCTAssertTrue(open.waitForExistence(timeout: 30), "the form was not imported")

        app.bringIntoView(open)
        open.tap()

        XCTAssertTrue(app.element("health.private").waitForExistence(timeout: 10), "her health section did not open")
        XCTAssertFalse(open.exists, "seeing it clears the card")
    }

    func testADeletionRequestLeadsToTheExport() {
        let app = launch()
        app.openAlertsTab()
        let export = app.buttons["alerts.mailbox.\(Self.deletionID).export"]
        XCTAssertTrue(export.waitForExistence(timeout: 30), "the request was not matched to Camila")

        app.bringIntoView(export)
        export.tap()

        let close = app.buttons["exportRecord.closeButton"]
        XCTAssertTrue(close.waitForExistence(timeout: 10), "the export did not open")
        close.tap()

        // JOURNEY-01: the card says by when to answer (D73: a business in Brazil). D74: a deletion request is told only
        // once the data is deleted and the server confirmed it, never after the export alone.
        let tell = app.buttons["alerts.mailbox.\(Self.deletionID).tell"]
        XCTAssertTrue(app.element("alerts.mailbox.\(Self.deletionID)").label.contains("answer by"))
        XCTAssertFalse(tell.exists, "Tell the client is offered before the data was deleted")

        let delete = app.buttons["alerts.mailbox.\(Self.deletionID).deleteData"]
        app.bringIntoView(delete)
        delete.tap()
        let confirm = app.buttons["clientEdit.deleteDataConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 10), "the deletion was not confirmed")
        confirm.tap()

        XCTAssertTrue(tell.waitForExistence(timeout: 15), "Tell the client is not offered after the deletion")
    }

    /// D74: the server refuses the deletion for good: the card says so, offers Try again and no Tell; once the second
    /// try went through, Tell is offered.
    func testARefusedDeletionCanBeTriedAgain() {
        let app = launch(inbox: "mailboxRefusesDeletion")
        app.openAlertsTab()
        let delete = app.buttons["alerts.mailbox.\(Self.deletionID).deleteData"]
        XCTAssertTrue(delete.waitForExistence(timeout: 30), "the request was not matched to Camila")

        app.bringIntoView(delete)
        delete.tap()
        let confirm = app.buttons["clientEdit.deleteDataConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 10), "the deletion was not confirmed")
        confirm.tap()

        let retry = app.buttons["alerts.mailbox.\(Self.deletionID).retryDeletion"]
        let tell = app.buttons["alerts.mailbox.\(Self.deletionID).tell"]
        XCTAssertTrue(retry.waitForExistence(timeout: 15), "the refused deletion offers no Try again")
        XCTAssertFalse(tell.exists, "Tell the client is offered although the server kept the data")

        app.bringIntoView(retry)
        retry.tap()
        XCTAssertTrue(tell.waitForExistence(timeout: 15), "Tell the client is not offered after the second try")
        XCTAssertFalse(retry.exists)
    }

    func testAFormNoBookingMatchesGoesIntoTheChosenRecord() {
        let app = launch()
        app.openAlertsTab()
        let choose = app.buttons["alerts.mailbox.\(Self.unmatchedID).chooseClient"]
        XCTAssertTrue(choose.waitForExistence(timeout: 30), "the unmatched form is not offered")

        app.bringIntoView(choose)
        choose.tap()
        let client = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "clientPicker.client.")
        ).firstMatch
        XCTAssertTrue(client.waitForExistence(timeout: 10), "no client to choose")
        client.tap()

        XCTAssertTrue(
            app.element("alerts.mailbox.imported.\(Self.unmatchedID)").waitForExistence(timeout: 15),
            "the form did not go into the chosen record"
        )
        XCTAssertFalse(choose.exists)
    }

    // MARK: - Helpers

    private func launch(inbox: String = "mailbox", extra: [String] = []) -> XCUIApplication {
        XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiInbox", inbox] + extra)
    }
}
