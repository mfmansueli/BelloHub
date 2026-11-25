//
//  AppointmentUITests.swift
//  BelloHubUITests
//

import XCTest

/// The visit screens: open a seeded visit, cancel it, and mark another visit as a no-show. The Calendar tab that pushes
/// the visit belongs to another slice, so the test opens it through the debug list (`-uiRoute appointments`).
@MainActor
final class AppointmentUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testOpenAVisitAndCancelIt() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.upcoming")

        XCTAssertTrue(app.staticTexts["appointment.clientName"].waitForExistence(timeout: 20))
        XCTAssertEqual(app.staticTexts["appointment.clientName"].label, "Ana Costa")

        app.scrollToAndTap("appointment.cancelButton")
        XCTAssertTrue(app.element("cancelAppointment.form").waitForExistence(timeout: 8))
        app.tapButton("cancelAppointment.confirmButton")

        XCTAssertTrue(app.element("cancelAppointment.done").waitForExistence(timeout: 10))
        app.tapButton("cancelAppointment.doneButton")
        XCTAssertTrue(app.staticTexts["appointment.statusChip"].waitForExistence(timeout: 8))
    }

    func testMarkAMissedVisitAsANoShow() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.missed")

        XCTAssertTrue(app.staticTexts["appointment.clientName"].waitForExistence(timeout: 20))
        app.scrollToAndTap("appointment.noShowButton")
        XCTAssertTrue(app.element("noShowMark.form").waitForExistence(timeout: 8))
        app.tapButton("noShowMark.confirmButton")

        XCTAssertTrue(app.element("noShowMark.done").waitForExistence(timeout: 10))
        app.tapButton("noShowMark.doneButton")
        XCTAssertTrue(app.staticTexts["appointment.statusChip"].waitForExistence(timeout: 8))
    }

    /// WORK-06: a missed visit leads to "Book a new time", and a no-show marked by mistake is undone right after.
    func testANoShowOffersANewTimeAndCanBeUndone() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.missed")
        XCTAssertTrue(app.staticTexts["appointment.clientName"].waitForExistence(timeout: 20))
        app.scrollToAndTap("appointment.noShowButton")
        app.tapButton("noShowMark.confirmButton")
        XCTAssertTrue(app.element("noShowMark.done").waitForExistence(timeout: 10))
        app.tapButton("noShowMark.doneButton")

        app.scrollToAndTap("appointment.bookAgainButton")
        XCTAssertTrue(app.element("newAppointment.confirmButton").waitForExistence(timeout: 8),
                      "Book a new time did not open New appointment")
        app.tapButton("newAppointment.cancelButton")

        app.scrollToAndTap("appointment.undoNoShowButton")
        app.scrollToAndTap("appointment.completeButton")
        // Completing it again asks to register the visit: it was open again after the undo.
        XCTAssertTrue(app.buttons["appointment.registerNowButton"].waitForExistence(timeout: 8),
                      "the visit was not open again after the undo")
    }

    /// WORK-06: "Mark completed" tapped by mistake is undone from the visit.
    func testAMistakenCompleteIsUndone() {
        let app = XCUIApplication.launchedOnAppointments()
        app.tapButton("debugAppointments.missed")
        XCTAssertTrue(app.staticTexts["appointment.clientName"].waitForExistence(timeout: 20))
        app.scrollToAndTap("appointment.completeButton")
        // "Register now?" shows as a popover on iOS 26 (its Later button is the tap outside).
        XCTAssertTrue(app.buttons["appointment.registerNowButton"].waitForExistence(timeout: 8))
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.92)).tap()

        app.scrollToAndTap("appointment.undoCompleteButton")
        XCTAssertTrue(app.buttons["appointment.completeButton"].waitForExistence(timeout: 8),
                      "Mark completed is not offered again after the undo")
    }
}
