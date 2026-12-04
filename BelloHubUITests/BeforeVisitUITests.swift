//
//  BeforeVisitUITests.swift
//  BelloHubUITests
//

import XCTest

/// Before the visit (9A to 9E): what matters is on Home and opens the same summary on the appointment.
@MainActor
final class BeforeVisitUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testHomeShowsWhatMattersAndOpensTheSameSummary() {
        let app = XCUIApplication.launchedForUITests(locale: "pt-BR", arguments: XCUIApplication.boardArguments())
        let summary = app.element("home.next.summary")
        XCTAssertTrue(summary.waitToExist(timeout: 15), "no summary on Home")
        XCTAssertTrue(summary.label.contains("Fragrância"), summary.label)
        summary.tap()
        let important = app.element("appointment.beforeVisit.important")
        XCTAssertTrue(important.waitToExist(timeout: 10), "no summary on the appointment")
        XCTAssertTrue(important.label.contains("Fragrância"), important.label)
        app.goBack()

        let first = app.buttons["home.visit.\(XCUIApplication.BoardSeed.renataVisit)"]
        XCTAssertTrue(app.scrollUntilExists(first), "no first visit on Home")
        app.bringIntoView(first)
        first.tap()
        XCTAssertTrue(app.element("appointment.beforeVisit.firstTime").waitToExist(timeout: 10), "no first-time card")
        // She has not confirmed yet, so the pill says that; a confirmed first visit says New (AppointmentChips).
        XCTAssertTrue(app.staticTexts["appointment.statusChip"].exists, "the visit's card does not say how it stands")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["appointment.healthLink"]), "no way into Health and consents")
        XCTAssertFalse(app.element("preVisit.line.healthForm").exists, "the health form is offered twice")
    }
}
