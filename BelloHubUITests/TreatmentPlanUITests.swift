//
//  TreatmentPlanUITests.swift
//  BelloHubUITests
//

import XCTest

/// Treatment plans (D62-9, WORK-01) for the seeded client Ana Costa: a plan written from her record's menu, then
/// session 1 booked from the plan, which opens New appointment in that plan and shows the session as booked.
@MainActor
final class TreatmentPlanUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testCreateAPlanFromTheRecordAndBookSessionOne() {
        // New appointment counts from next Tuesday at noon (UTC), not the clock: a working day with free times in
        // the seeded week, whatever day the test runs (a Saturday had none).
        let app = XCUIApplication.launchedOnSeededProfile(arguments: ["-uiNow", Self.nextTuesdayNoon()])

        app.chooseRecordMenuItem("clientRecord.menu.newPlan", expecting: "sessionPlan.form")
        XCTAssertTrue(app.element("sessionPlan.timeline").waitToExist(timeout: 10))
        app.type("Legs", intoField: "sessionPlan.nameField")
        app.dismissKeyboard()
        app.tapButton("sessionPlan.saveButton")

        // Saved: the plan runs, so its one action is to book the first session.
        let book = app.buttons["sessionPlan.bookButton"]
        XCTAssertTrue(book.waitToExist(timeout: 10), "no Book session after saving the plan")
        XCTAssertTrue(app.element("sessionPlan.menu").exists)
        book.tap()

        // New appointment opens for Ana, inside the plan.
        XCTAssertTrue(app.element("newAppointment.confirmButton").waitToExist(timeout: 10))
        XCTAssertTrue(app.element("newAppointment.planPicker").waitToExist(timeout: 10), "the plan is not chosen")
        app.choose("newAppointment.service.0", from: "newAppointment.serviceRow")
        let slot = app.buttons["newAppointment.slot.0"]
        XCTAssertTrue(slot.waitToExist(timeout: 5), "no open time on the day New appointment opened on")
        app.scrollAboveBottomBar(slot)
        slot.tap()
        let confirm = app.buttons["newAppointment.confirmButton"]
        app.scrollAboveBottomBar(confirm)
        XCTAssertTrue(confirm.isEnabled, "Book stays off with a time chosen")
        confirm.tap()
        XCTAssertTrue(app.element("newAppointment.booked.title").waitToExist(timeout: 15), "not booked")
        app.tapButton("newAppointment.booked.doneButton")

        // Back on the plan: session 1 is booked and the next one to book is session 2.
        let first = app.element("sessionPlan.step.1")
        XCTAssertTrue(first.waitToExist(timeout: 10))
        XCTAssertTrue(waitForLabel(of: first, containing: "Booked"), "session 1 is not booked: \(first.label)")
        XCTAssertTrue(app.buttons["sessionPlan.bookButton"].waitToExist(timeout: 10))
    }

    // MARK: - Helpers

    /// Next Tuesday, 12:00 UTC (a Tuesday in every time zone the seeds use), as `-uiNow` reads it.
    private static func nextTuesdayNoon() -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        let tuesday = calendar.nextDate(
            after: Date(), matching: DateComponents(hour: 12, minute: 0, weekday: 3), matchingPolicy: .nextTime
        ) ?? Date()
        return tuesday.formatted(.iso8601)
    }

    private func waitForLabel(of element: XCUIElement, containing text: String) -> Bool {
        XCUIElement.poll(timeout: 10) { element.exists && element.label.contains(text) }
    }
}
