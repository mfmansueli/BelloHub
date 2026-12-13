//
//  NewAppointmentUITests.swift
//  BelloHubUITests
//

import XCTest

/// New appointment's own flow (track D, W5): the corner Book that says what is missing, and the note for this visit.
@MainActor
final class NewAppointmentUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// Decision 2 (D316): Book in the corner says what is missing instead of dimming, then books the visit with its
    /// note and the live line under it (D318). The overlap rule (D317) is the unit tests'.
    func testBookSaysWhatIsMissingThenBooksWithANote() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clients", "-uiCalendar"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        app.openCalendarTab()
        let slot = app.firstTappableSlot()
        XCTAssertNotNil(slot, "no free hour could be tapped")
        slot?.tap()
        let book = app.buttons["newAppointment.confirmButton"]
        XCTAssertTrue(book.waitToExist(timeout: 5))
        XCTAssertTrue(book.isEnabled, "Book never dims")
        book.tap()
        XCTAssertTrue(app.element("newAppointment.clientHint").waitToExist(timeout: 5), "no line under Client")

        app.choose("newAppointment.client.0", from: "newAppointment.clientRow")
        app.choose("newAppointment.service.0", from: "newAppointment.serviceRow")
        let note = app.element("newAppointment.noteField")
        for _ in 0 ..< 4 where !note.isHittable { app.swipeUp() }
        XCTAssertTrue(app.element("newAppointment.noteField.appearsIn").exists, "no Shows in line under the note")
        note.tap()
        note.typeText("Has a question about the peel")
        book.tap()
        XCTAssertTrue(app.element("newAppointment.booked.title").waitToExist(timeout: 8), "it did not book")
        app.tapButton("newAppointment.booked.doneButton")
        XCTAssertTrue(app.calendarVisits.firstMatch.waitToExist(timeout: 5), "the visit is not in the calendar")
    }
}
