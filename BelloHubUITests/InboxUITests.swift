//
//  InboxUITests.swift
//  BelloHubUITests
//

import XCTest

/// Stage S8, screens 2.9 to 2.11 against the in-memory inbox server (`-uiInbox fixtures`): a booking request held by
/// the no-show limit is approved with the count reset, a reschedule request is accepted, and the time a client
/// cancelled is offered to somebody on the waitlist. One flow per test, in the UISmoke plan.
@MainActor
final class InboxUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testApprovingABookingRequestWithTheCountReset() {
        let app = launchedOnAlerts()
        app.scrollToAndTap(prefix: "alerts.request.req-ana")
        XCTAssertTrue(app.element("bookingRequest.reason").waitToExist(timeout: 5), "the reason is missing")
        XCTAssertTrue(app.element("bookingRequest.client").label.contains("Ana Costa"))

        app.bringIntoView(app.switches["bookingRequest.resetCountToggle"])
        app.flip(app.switches["bookingRequest.resetCountToggle"])
        app.tapButton("bookingRequest.acceptButton")
        XCTAssertTrue(app.element("bookingRequest.outcome").waitToExist(timeout: 10), "no outcome")
        XCTAssertFalse(app.buttons["bookingRequest.acceptButton"].exists, "the answer buttons stayed")

        // HOME-04: the screen does not end on a sentence: Open visit and Message are there once the visit arrived.
        XCTAssertTrue(app.buttons["bookingRequest.next.message"].waitToExist(timeout: 10), "no Message")
        let openVisit = app.buttons["bookingRequest.next.openVisit"]
        XCTAssertTrue(openVisit.waitToExist(timeout: 10), "no Open visit")
        openVisit.tap()
        XCTAssertTrue(app.element("appointment.detail").waitToExist(timeout: 5), "the visit did not open")
        app.goBack()

        // Back on Alerts, the request is gone from the list.
        app.goBack()
        XCTAssertTrue(app.element("alerts.screen").waitToExist(timeout: 5))
        XCTAssertTrue(
            app.waitUntilGone(app.element("alerts.request.req-ana"), timeout: 8), "the answered request is still listed"
        )
    }

    /// A30 (D237): once a new client's request is accepted and her visit is on the iPhone, the next step is "Send health
    /// form": Send opens her message with the form, and Later puts the suggestion away.
    func testAcceptingANewClientOffersTheHealthForm() {
        let app = launchedOnAlerts()
        app.scrollToAndTap(prefix: "alerts.request.req-ana")
        XCTAssertTrue(app.element("bookingRequest.client").waitToExist(timeout: 5))
        app.tapButton("bookingRequest.acceptButton")
        XCTAssertTrue(app.buttons["bookingRequest.next.openVisit"].waitToExist(timeout: 10), "the visit did not arrive")

        let send = app.buttons["bookingRequest.healthFormNext.send"]
        XCTAssertTrue(send.waitToExist(timeout: 10), "no Send health form for a new client")
        app.bringIntoView(send)
        send.tap()
        XCTAssertTrue(app.element("clientMessage.form").waitToExist(timeout: 10), "Send did not open her message")
        app.tapButton("clientMessage.closeButton")

        let later = app.buttons["bookingRequest.healthFormNext.later"]
        XCTAssertTrue(later.waitToExist(timeout: 5), "the suggestion left after Send was closed")
        app.bringIntoView(later)
        later.tap()
        XCTAssertTrue(app.waitUntilGone(send), "Later did not put the suggestion away")
    }

    /// verify-fallback: a request made with "Confirm on WhatsApp" carries the "Not verified" badge with its reference,
    /// no guessed reason, and approving works as for any request.
    func testAnUnverifiedRequestShowsItsBadgeAndCanBeApproved() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiInbox", "unverified"])
        app.openAlertsTab()
        XCTAssertTrue(app.element("alerts.request.req-ana").waitToExist(timeout: 10), "the inbox did not sync")
        app.scrollToAndTap(prefix: "alerts.request.req-ana")

        XCTAssertTrue(app.element("bookingRequest.unverified").waitToExist(timeout: 5), "the badge is missing")
        XCTAssertTrue(app.element("bookingRequest.unverified").label.contains("K7M2P"), "the reference is missing")
        XCTAssertTrue(app.element("bookingRequest.unverified.releases").exists, "the release time is missing")
        XCTAssertFalse(app.element("bookingRequest.reason").exists, "a reason was guessed")
        XCTAssertFalse(app.element("bookingRequest.historyButton").exists, "a reason was guessed")

        app.tapButton("bookingRequest.acceptButton")
        XCTAssertTrue(app.element("bookingRequest.outcome").waitToExist(timeout: 10), "no outcome")
        XCTAssertFalse(app.element("bookingRequest.unverified").exists, "the badge stayed after the answer")
    }

    /// D61: Lara books online after the first 10 free clients and the professional has no plan. Approve opens the
    /// paywall; once she buys, Lara is accepted without another tap on the request.
    func testANewClientAfterTheFreeTenIsAcceptedOnceSheHasThePlan() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiInbox", "newClientHeld", "-uiRegisteredClients", "10", "-uiPlan", "none"
        ])
        app.openAlertsTab()
        XCTAssertTrue(app.element("alerts.request.req-lara").waitToExist(timeout: 10), "the inbox did not sync")
        app.scrollToAndTap(prefix: "alerts.request.req-lara")
        XCTAssertTrue(
            app.element("bookingRequest.reason.planNeeded").waitToExist(timeout: 5), "the plan notice is missing"
        )

        app.tapButton("bookingRequest.acceptButton")
        XCTAssertTrue(app.staticTexts["plan.headline"].waitToExist(timeout: 5), "Approve did not open the plan")
        app.bringIntoView(app.buttons["plan.buyButton"])
        app.tapButton("plan.buyButton")
        // The welcome to Pro shows once; Continue closes it and the paywall (SET-07), and the approval goes on.
        app.tapButton("plan.welcome.continueButton")
        XCTAssertTrue(app.waitUntilGone(app.staticTexts["plan.headline"]), "the purchase did not close the paywall")

        XCTAssertTrue(app.element("bookingRequest.outcome").waitToExist(timeout: 10), "Lara was not accepted")
        XCTAssertFalse(app.buttons["bookingRequest.acceptButton"].exists, "the answer buttons stayed")
    }

    /// HOME-04: Decline e-mails the client, so it asks first and offers to suggest another time instead.
    func testDecliningABookingRequestAsksFirst() {
        let app = launchedOnAlerts()
        app.scrollToAndTap(prefix: "alerts.request.req-ana")
        XCTAssertTrue(app.element("bookingRequest.client").waitToExist(timeout: 5))

        app.tapButton("bookingRequest.declineButton")
        app.tapButton("bookingRequest.declineSuggestButton")
        XCTAssertTrue(
            app.buttons["bookingRequest.suggest.sendButton"].waitToExist(timeout: 5),
            "Suggest instead did not open the suggestion"
        )
        app.tapButton("bookingRequest.suggest.closeButton")

        // Decline, confirmed: the request ends declined and only a message is offered.
        app.tapButton("bookingRequest.declineButton")
        app.tapButton("bookingRequest.declineConfirmButton")
        XCTAssertTrue(app.element("bookingRequest.outcome").waitToExist(timeout: 10), "no outcome")
        XCTAssertTrue(app.buttons["bookingRequest.next.message"].waitToExist(timeout: 5), "no Message")
        XCTAssertFalse(app.buttons["bookingRequest.next.openVisit"].exists, "Open visit after a decline")
    }

    /// S5: her answer reaches the server after her other device declined the request: the screen shows that answer
    /// and says where it came from, with no error line.
    func testAnAnswerAfterAnotherDeviceAnsweredShowsThatAnswer() {
        let app = launchedOnAlerts(inbox: "answeredElsewhere")
        app.scrollToAndTap(prefix: "alerts.request.req-ana")
        XCTAssertTrue(app.element("bookingRequest.client").waitToExist(timeout: 5))

        app.tapButton("bookingRequest.acceptButton")
        XCTAssertTrue(
            app.element("bookingRequest.outcome.answeredElsewhere").waitToExist(timeout: 10),
            "the other device's answer is not shown as such"
        )
        XCTAssertFalse(app.element("bookingRequest.error").exists, "an error line for an answer that came second")
        XCTAssertFalse(app.buttons["bookingRequest.acceptButton"].exists, "the answer buttons stayed")
    }

    func testAcceptingARescheduleRequest() {
        let app = launchedOnAlerts()
        app.scrollToAndTap(prefix: "alerts.reschedule.rr-camila")
        XCTAssertTrue(app.element("rescheduleRequest.requested").waitToExist(timeout: 5), "no asked time")
        XCTAssertTrue(app.element("rescheduleRequest.current").exists)
        XCTAssertTrue(app.element("rescheduleRequest.note").exists, "the client's note is missing")

        app.tapButton("rescheduleRequest.acceptButton")
        XCTAssertTrue(app.element("rescheduleRequest.outcome").waitToExist(timeout: 10), "no outcome")
        XCTAssertFalse(app.buttons["rescheduleRequest.declineButton"].exists, "the answer buttons stayed")
    }

    func testOfferingTheOpenTimeToSomebodyWaiting() {
        let app = launchedOnAlerts()
        app.scrollToAndTap(prefix: "alerts.waitlist")
        XCTAssertTrue(app.element("waitlist.openTime").waitToExist(timeout: 5), "no open time")
        XCTAssertTrue(app.element("waitlist.openTime").label.contains("Júlia Mendes"))
        XCTAssertTrue(app.element("waitlist.person.wl-paula").exists)

        app.tapButton("waitlist.offer.wl-paula")
        XCTAssertTrue(
            app.waitUntilGone(app.buttons["waitlist.offer.wl-paula"], timeout: 8), "Paula's offer button stayed"
        )
        XCTAssertTrue(app.buttons["waitlist.offer.wl-marina"].exists, "the others can still be offered")
    }

    /// What clients did through the link shows under Booking activity; "Mark all as seen" clears it (HOME-INBOX-10),
    /// says so in a toast, and the toast's Undo brings the section back (TS-04, I18).
    func testBookingActivityIsShownAndCanBeMarkedSeen() {
        let app = launchedOnAlerts(extra: ["-uiToastHold"])
        let allSeen = app.buttons["alerts.activity.allSeen"]
        XCTAssertTrue(app.scrollUntilExists(allSeen), "no booking activity")
        allSeen.tap()
        XCTAssertTrue(app.waitUntilGone(allSeen))
        XCTAssertTrue(app.staticTexts["toast.message.done"].waitToExist(timeout: 5), "no toast")

        let undo = app.buttons["toast.action"]
        XCTAssertTrue(undo.waitToExist(timeout: 5), "the toast has no Undo")
        undo.tap()
        XCTAssertTrue(app.scrollUntilExists(allSeen), "Undo did not bring the activity back")
    }

    // MARK: - Helpers

    private func launchedOnAlerts(inbox: String = "fixtures", extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiInbox", inbox] + extra
        )
        app.openAlertsTab()
        XCTAssertTrue(app.element("alerts.request.req-ana").waitToExist(timeout: 10), "the inbox did not sync")
        return app
    }
}
