//
//  BookingStatusUITests.swift
//  BelloHubUITests
//

import XCTest

/// A link booking's state is the same in the app as on the server after the app comes back to the foreground
/// (fix-booking-status, the owner's two reports of 2026-10-12). The in-memory server (`-uiInbox`) serves Bianca's
/// confirmed booking half an hour from now; leaving the app and coming back runs the foreground sync, as on her iPhone
/// after WhatsApp.
@MainActor
final class BookingStatusUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// The client moved her booking to another day on her manage page and then cancelled it while the app was away.
    func testAVisitTheClientMovedAndCancelledOnTheWebLeavesHome() throws {
        let app = try launchedWithBiancaNext(scenario: "clientOnTheWeb")

        leaveAndComeBack(app)

        let gone = NSPredicate { _, _ in
            let next = app.element("home.next.client")
            return !next.exists || !next.label.contains("Bianca")
        }
        expectation(for: gone, evaluatedWith: nil)
        waitForExpectations(timeout: 20)
    }

    /// D202 (the owner's iPhone 18 Pro Max, 2026-12-07): the client moves her visit on the web while the app stays
    /// open, with no notification. Choosing the Agenda reads the server when its copy is stale, and pulling down reads
    /// it now; either way the visit leaves today's page for its new day, with no trip to the background.
    func testAMoveTheClientMadeOnTheWebReachesTheAgendaWithoutLeavingTheApp() throws {
        let app = try launchedWithBiancaNext(scenario: "clientMovesOnTheWeb")
        app.openCalendarTab()
        let visit = app.firstCalendarVisitOnScreen
        XCTAssertTrue(visit.waitToExist(timeout: 10), "Bianca's visit is not on today's page")

        // The server serves the move from eight seconds after the first read: pull until a read brings it. The visit's
        // new day is the next page, drawn off screen, so the check is on the page shown.
        var moved = false
        for _ in 0..<6 where !moved {
            pullToRefresh(app)
            let empty = NSPredicate { _, _ in MainActor.assumeIsolated { app.calendarVisitsOnScreen.isEmpty } }
            moved = XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: empty, object: nil)], timeout: 5)
                == .completed
        }
        XCTAssertTrue(moved, "the visit the client moved is still at its old time")
    }

    /// She cancelled the visit in the app; the foreground sync after WhatsApp must not bring "Confirmed" back.
    func testAVisitSheCancelledStaysCancelledAfterTheAppComesBack() throws {
        let app = try launchedWithBiancaNext(scenario: "linkVisit")
        app.tapButton("home.next.open")
        XCTAssertTrue(app.element("appointment.detail").waitToExist(timeout: 10), "the visit did not open")

        app.scrollToAndTap("appointment.cancelButton")
        XCTAssertTrue(app.element("cancelAppointment.form").waitToExist(timeout: 8))
        app.tapButton("cancelAppointment.confirmButton")
        XCTAssertTrue(app.element("cancelAppointment.done").waitToExist(timeout: 10))
        app.tapButton("cancelAppointment.doneButton")
        let chip = app.staticTexts.matching(identifier: "appointment.statusChip").firstMatch
        XCTAssertTrue(chip.waitToExist(timeout: 8))
        XCTAssertEqual(chip.label, "Canceled")

        leaveAndComeBack(app)

        XCTAssertTrue(chip.waitToExist(timeout: 20), "the visit screen did not come back")
        // The sync runs right after the app is active again; give it time to (wrongly) put "Confirmed" back.
        let confirmed = NSPredicate { _, _ in chip.exists && chip.label == "Confirmed" }
        let reverted = expectation(for: confirmed, evaluatedWith: nil)
        reverted.isInverted = true
        wait(for: [reverted], timeout: 5)
        XCTAssertEqual(chip.label, "Canceled")
    }

    /// WORK-06: she cancelled a link visit by mistake and undid it right away; the booking site restores it, so the
    /// foreground sync does not bring "Canceled" back.
    func testHerCancelOfALinkVisitIsUndoneAndStaysOpen() throws {
        let app = try launchedWithBiancaNext(scenario: "linkVisit")
        app.tapButton("home.next.open")
        XCTAssertTrue(app.element("appointment.detail").waitToExist(timeout: 10), "the visit did not open")
        app.scrollToAndTap("appointment.cancelButton")
        XCTAssertTrue(app.element("cancelAppointment.form").waitToExist(timeout: 8))
        app.tapButton("cancelAppointment.confirmButton")
        XCTAssertTrue(app.element("cancelAppointment.done").waitToExist(timeout: 10))
        app.tapButton("cancelAppointment.doneButton")

        app.scrollToAndTap("appointment.undoCancelButton")
        XCTAssertTrue(app.buttons["appointment.cancelButton"].waitToExist(timeout: 8),
                      "Cancel is not offered again after the undo")

        leaveAndComeBack(app)

        // Her first visit, confirmed again: the line says New, and the status pill is back only if it is canceled.
        XCTAssertTrue(app.staticTexts["appointment.firstVisitChip"].waitToExist(timeout: 20),
                      "the visit screen did not come back")
        let chip = app.staticTexts.matching(identifier: "appointment.statusChip").firstMatch
        let cancelled = NSPredicate { _, _ in chip.exists && chip.label == "Canceled" }
        let reverted = expectation(for: cancelled, evaluatedWith: nil)
        reverted.isInverted = true
        wait(for: [reverted], timeout: 5)
    }

    /// She moved a link visit in the app and the booking site refused the new time: the visit says so and offers her
    /// choices, and "Keep the current time" puts the notice away (CALENDAR-APPOINTMENTS-07).
    func testAMoveTheBookingSiteRefusesIsShownOnTheVisit() throws {
        let app = try launchedWithBiancaNext(scenario: "refusesMove")
        app.tapButton("home.next.open")
        XCTAssertTrue(app.element("appointment.detail").waitToExist(timeout: 10), "the visit did not open")

        app.scrollToAndTap("appointment.rescheduleButton")
        XCTAssertTrue(app.element("appointmentEdit.form").waitToExist(timeout: 5))
        let times = app.chips(prefix: "reschedule.slot.")
        XCTAssertFalse(times.isEmpty, "no free time to move the visit to")
        times.last?.tap()
        app.tapButton("appointmentEdit.saveButton")
        XCTAssertTrue(app.element("reschedule.done").waitToExist(timeout: 8), "the move was not confirmed")
        app.tapButton("reschedule.done.backButton")

        XCTAssertTrue(app.element("appointment.moveRefused").waitToExist(timeout: 20), "the refusal is not shown")
        XCTAssertTrue(app.buttons["appointment.moveRefused.chooseTime"].exists)
        app.scrollToAndTap("appointment.moveRefused.keep")
        XCTAssertTrue(app.waitUntilGone(app.element("appointment.moveRefused")))
    }

    // MARK: - Helpers

    /// Home in English (the chip's words are compared) with Bianca's booking as the next visit. Skipped in the last
    /// half hour before midnight in the business zone, when her visit would be tomorrow's.
    private func launchedWithBiancaNext(scenario: String) throws -> XCUIApplication {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        let minutes = calendar.component(.hour, from: Date()) * 60 + calendar.component(.minute, from: Date())
        if minutes >= 23 * 60 + 20 { throw XCTSkip("Bianca's visit would be tomorrow in São Paulo") }
        let app = XCUIApplication.launchedForUITests(
            locale: "en", arguments: ["-uiSeed", "onboarded", "-uiInbox", scenario]
        )
        let next = app.element("home.next.client")
        XCTAssertTrue(next.waitToExist(timeout: 20), "the link booking did not reach Home")
        XCTAssertTrue(next.label.contains("Bianca"), "the next visit is \(next.label)")
        return app
    }

    /// Pulls today's page down from its top, as her thumb does.
    private func pullToRefresh(_ app: XCUIApplication) {
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
        top.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85)))
    }

    /// Home button, then the app again: the foreground sync runs (and the lock, if any, opens with the test's Face ID).
    private func leaveAndComeBack(_ app: XCUIApplication) {
        XCUIDevice.shared.press(.home)
        let left = expectation(for: NSPredicate { _, _ in app.state != .runningForeground }, evaluatedWith: nil)
        wait(for: [left], timeout: 10)
        app.activate()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10))
    }
}
