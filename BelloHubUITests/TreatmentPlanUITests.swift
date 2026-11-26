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
        XCTAssertTrue(app.element("sessionPlan.timeline").waitForExistence(timeout: 10))
        app.type("Legs", intoField: "sessionPlan.nameField")
        app.dismissKeyboard()
        app.tapButton("sessionPlan.saveButton")

        // Saved: the plan runs, so its one action is to book the first session.
        let book = app.buttons["sessionPlan.bookButton"]
        XCTAssertTrue(book.waitForExistence(timeout: 10), "no Book session after saving the plan")
        XCTAssertTrue(app.element("sessionPlan.menu").exists)
        book.tap()

        // New appointment opens for Ana, inside the plan.
        XCTAssertTrue(app.element("newAppointment.confirmButton").waitForExistence(timeout: 10))
        XCTAssertTrue(app.element("newAppointment.planPicker").waitForExistence(timeout: 10), "the plan is not chosen")
        if app.buttons["newAppointment.service.0"].waitForExistence(timeout: 3) {
            app.tapButton("newAppointment.service.0")
        }
        XCTAssertTrue(chooseFirstOpenTime(in: app), "no open time in the next days")
        let confirm = app.buttons["newAppointment.confirmButton"]
        app.scrollAboveBottomBar(confirm)
        XCTAssertTrue(confirm.isEnabled, "Book stays off with a time chosen")
        confirm.tap()
        XCTAssertTrue(app.element("newAppointment.booked.title").waitForExistence(timeout: 15), "not booked")
        app.tapButton("newAppointment.booked.doneButton")

        // Back on the plan: session 1 is booked and the next one to book is session 2.
        let first = app.element("sessionPlan.step.1")
        XCTAssertTrue(first.waitForExistence(timeout: 10))
        XCTAssertTrue(waitForLabel(of: first, containing: "Booked"), "session 1 is not booked: \(first.label)")
        XCTAssertTrue(app.buttons["sessionPlan.bookButton"].waitForExistence(timeout: 10))
    }

    // MARK: - Helpers

    /// Picks the first open time of the day New appointment opened on, or of the next days that have one.
    private func chooseFirstOpenTime(in app: XCUIApplication) -> Bool {
        for index in 0..<7 {
            if index > 0 {
                let day = app.buttons["newAppointment.day.\(index)"]
                guard day.waitForExistence(timeout: 3) else { return false }
                app.scrollAboveBottomBar(day)
                day.tap()
            }
            let slot = app.buttons["newAppointment.slot.0"]
            if slot.waitForExistence(timeout: 3) {
                app.scrollAboveBottomBar(slot)
                slot.tap()
                return true
            }
        }
        return false
    }

    private func waitForLabel(of element: XCUIElement, containing text: String) -> Bool {
        let predicate = NSPredicate(format: "label CONTAINS %@", text)
        return XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: predicate, object: element)], timeout: 10)
            == .completed
    }
}
