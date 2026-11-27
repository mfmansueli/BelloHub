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
        let app = XCUIApplication.launchedOnSeededProfile()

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
        if app.buttons["newAppointment.service.0"].waitToExist(timeout: 3) {
            app.tapButton("newAppointment.service.0")
        }
        XCTAssertTrue(chooseFirstOpenTime(in: app), "no open time in the next days")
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

    /// Picks the first open time of the day New appointment opened on, or of the next days that have one. Late in the
    /// evening today has none left (QA-04a: the 23:13 Full run), so "Next day" moves on until a day has a time.
    private func chooseFirstOpenTime(in app: XCUIApplication) -> Bool {
        for _ in 0..<7 {
            let slot = app.buttons["newAppointment.slot.0"]
            if slot.waitToExist(timeout: 3) {
                app.scrollAboveBottomBar(slot)
                slot.tap()
                return true
            }
            let nextDay = app.buttons["newAppointment.nextDayButton"]
            guard nextDay.exists else { return false }
            app.scrollAboveBottomBar(nextDay)
            nextDay.tap()
        }
        return false
    }

    private func waitForLabel(of element: XCUIElement, containing text: String) -> Bool {
        XCUIElement.poll(timeout: 10) { element.exists && element.label.contains(text) }
    }
}
