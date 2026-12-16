//
//  SendQueueUITests.swift
//  BelloHubUITests
//

import XCTest

/// The send queue (D176): Alerts in two parts ("To send" on top, "Updates" below), the calm line, "See all" with Now,
/// the next days and Done today ("I didn't send it" puts a message back), and the one-by-one sheet (Later and Don't
/// send move on to the next message). `-uiSendQueue` seeds four messages in Now (three with a phone), a birthday in 3
/// days and a return opened today.
@MainActor
final class SendQueueUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAlertsShowsToSendOnTopAndUpdatesBelow() throws {
        let app = launch(["-uiSendQueue", "-uiHome", "-uiVisitToClose"])
        let header = app.element("alerts.sendQueue")
        XCTAssertTrue(header.waitToExist(timeout: 10), "To send is not on Alerts")
        XCTAssertTrue(app.buttons["sendQueue.sendOneByOne"].waitToExist(timeout: 5), "no Send one by one")
        XCTAssertTrue(app.element("alerts.sendQueue.more").waitToExist(timeout: 5), "no line for the rest")
        let rows = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'sendQueue.send.' OR identifier BEGINSWITH 'sendQueue.addPhone.'"
        ))
        XCTAssertEqual(rows.count, 3, "Alerts shows at most 3 messages")
        let updates = app.element("alerts.section.notices")
        app.bringIntoView(updates)
        XCTAssertTrue(updates.exists, "no Updates header over the other alerts")
        XCTAssertLessThan(header.frame.minY, updates.frame.minY, "To send is not above Updates")
        // CV-EN1: the visit still to close ("To finish") leads the screen, above To send.
        let toFinish = app.element(withPrefix: "toClose.visit.")
        app.bringIntoView(toFinish)
        XCTAssertLessThan(toFinish.frame.minY, header.frame.minY, "To finish is not above To send")
        XCTAssertFalse(app.element("alerts.reachOut").exists, "the old To reach out row is still there")
    }

    func testNothingDueShowsTheCalmLine() throws {
        let app = launch(["-uiSendQueueCalm"])
        let calm = app.element("alerts.sendQueue.calm")
        XCTAssertTrue(calm.waitToExist(timeout: 10), "no calm line")
        XCTAssertFalse(app.buttons["sendQueue.sendOneByOne"].exists, "Send one by one with nothing to send")
        // FD-83: "See all" is said once, in the header; the calm line opens the same list without the word.
        XCTAssertFalse(calm.label.contains("See all"), calm.label)
        XCTAssertTrue(app.buttons["alerts.sendQueue.seeAll"].exists, "the header lost See all")
        calm.tap()
        XCTAssertTrue(app.element("sendQueue.screen").waitToExist(timeout: 5), "the calm line did not open the list")
    }

    func testSeeAllListsTheDayAndIDidntSendItPutsItBack() throws {
        let app = launch(["-uiSendQueue"])
        app.tapButton("alerts.sendQueue.seeAll")
        XCTAssertTrue(app.element("sendQueue.screen").waitToExist(timeout: 5), "See all did not open")
        XCTAssertTrue(app.element("sendQueue.section.now").waitToExist(timeout: 5), "no Now")
        XCTAssertTrue(app.element(withPrefix: "sendQueue.addPhone.").exists, "the client with no phone has no Add")
        let nextDays = app.element("sendQueue.section.day")
        app.bringIntoView(nextDays)
        XCTAssertTrue(nextDays.exists, "the birthday in 3 days is not under its day")

        let notSent = app.element(withPrefix: "sendQueue.notSent.")
        app.bringIntoView(notSent)
        XCTAssertTrue(notSent.exists, "Done today has no I didn't send it")
        notSent.tap()
        XCTAssertTrue(app.waitUntilGone(app.element("sendQueue.section.doneToday")), "the message stayed in Done today")
    }

    func testOneByOneMovesOnWithLaterAndDontSend() throws {
        let app = launch(["-uiSendQueue"])
        // The run takes the messages as they are at the tap (SendQueueRun), so the button must say 3 first. On Sunday
        // 2026-12-06 it said 2: opened on Alerts, the app planned with the starter Monday-to-Friday week (RootView now
        // reads her week when the app opens).
        let sendOneByOne = app.buttons["sendQueue.sendOneByOne"]
        XCTAssertTrue(sendOneByOne.waitToExist(timeout: 10), "no Send one by one")
        let three = XCUIElement.poll(timeout: 10) { sendOneByOne.label.hasSuffix("3") }
        XCTAssertTrue(three, "not 3 to send: \(sendOneByOne.label)")
        sendOneByOne.tap()
        let message = app.element("sendQueue.oneByOne.message")
        XCTAssertTrue(message.waitToExist(timeout: 5), "the sheet did not open on a message")
        XCTAssertTrue(app.buttons["sendQueue.oneByOne.open"].exists, "no Open in WhatsApp")
        XCTAssertTrue(app.element("sendQueue.oneByOne.otherWay").exists, "no Another way")

        let first = app.element("sendQueue.oneByOne.client").label
        app.tapButton("sendQueue.later")
        app.tapButton("sendQueue.later.tomorrow")
        XCTAssertTrue(waitForClient(in: app, toChangeFrom: first), "Later did not move on to the next message")

        app.tapButton("sendQueue.dontSend")
        app.tapButton("sendQueue.dontSend")
        XCTAssertTrue(app.element("sendQueue.oneByOne.done").waitToExist(timeout: 5), "the run did not end")
        app.tapButton("sendQueue.oneByOne.doneButton")

        // Only the client with no phone is left in Now: nothing to send one by one.
        let button = app.buttons["sendQueue.sendOneByOne"]
        XCTAssertTrue(button.waitToExist(timeout: 5), "To send left Alerts")
        XCTAssertFalse(button.isEnabled, "Send one by one still has messages")
    }

    // MARK: - Helpers

    /// P6 (A28): a form sent 3 days ago and not answered waits in "To send" as a reminder, with its own line.
    func testAFormNotAnsweredForTwoDaysWaitsAsAReminder() throws {
        let app = launch(["-uiSendQueue", "-uiFormReminder"])
        app.tapButton("alerts.sendQueue.seeAll")
        XCTAssertTrue(app.element("sendQueue.screen").waitToExist(timeout: 5), "See all did not open")
        // `SendQueueUITestSeeding.reminderLinkID`.
        let reminder = app.element("sendQueue.row.formReminder:5E9D0000-0000-4000-8000-000000000300")
        app.bringIntoView(reminder)
        XCTAssertTrue(reminder.exists, "no Reminder to answer for the form she sent")
    }

    private func launch(_ arguments: [String]) -> XCUIApplication {
        XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiTab", "alerts"] + arguments)
    }

    private func waitForClient(in app: XCUIApplication, toChangeFrom label: String) -> Bool {
        let changed = NSPredicate(format: "label != %@", label)
        let client = app.element("sendQueue.oneByOne.client")
        return XCTWaiter().wait(
            for: [XCTNSPredicateExpectation(predicate: changed, object: client)], timeout: 5
        ) == .completed
    }
}
