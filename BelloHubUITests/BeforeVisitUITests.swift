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
        // Her visit is 25 minutes away: what she wrote last time is on the card already (IN-31).
        XCTAssertTrue(summary.label.contains("Leve ardência"), "no Last time on the card: \(summary.label)")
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
        // She has not confirmed yet, so the pill says that; a confirmed first visit has no pill (AppointmentChips).
        XCTAssertTrue(app.staticTexts["appointment.statusChip"].exists, "the visit does not say how it stands")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["appointment.healthLink"]), "no way into Health and consents")
        XCTAssertFalse(app.element("preVisit.line.healthForm").exists, "the health form is offered twice")
    }

    /// P8 (F13, D247): the appointment shows the consent her service suggests under Before you start, with Sign here
    /// and Send, the same card as Register visit.
    func testTheAppointmentSuggestsTheServiceConsent() {
        let app = XCUIApplication.launchedForUITests(
            locale: "en", arguments: XCUIApplication.boardArguments("plain", ["-uiClientMode", "-uiCareMoments"])
        )
        let visit = app.buttons["home.visit.\(XCUIApplication.BoardSeed.renataVisit)"]
        XCTAssertTrue(visit.waitToExist(timeout: 15) || app.scrollUntilExists(visit), "no visit on Home")
        app.bringIntoView(visit)
        visit.tap()
        let consentID = "C0FFEE00-0000-4000-8000-0000000D0001"
        let row = app.element("appointment.care.consent.\(consentID)")
        XCTAssertTrue(row.waitToExist(timeout: 10) || app.scrollUntilExists(row), "no suggested consent")
        XCTAssertTrue(app.buttons["appointment.signHere.\(consentID)"].exists, "no Sign here")
        XCTAssertTrue(app.buttons["appointment.care.send.\(consentID)"].exists, "no Send")
    }

    /// P9 (F15a, D252): her health form is 8 months old, so the appointment offers Update here, which hands the
    /// iPhone to the client on the health form.
    func testUpdateHereOpensTheHealthFormInClientMode() {
        let app = XCUIApplication.launchedForUITests(
            locale: "en", arguments: XCUIApplication.boardArguments("plain", ["-uiClientMode", "-uiCareMoments"])
        )
        let visit = app.buttons["home.visit.\(XCUIApplication.BoardSeed.renataVisit)"]
        XCTAssertTrue(visit.waitToExist(timeout: 15) || app.scrollUntilExists(visit), "no visit on Home")
        app.bringIntoView(visit)
        visit.tap()
        let update = app.buttons["appointment.care.health.updateHere"]
        XCTAssertTrue(update.waitToExist(timeout: 10) || app.scrollUntilExists(update), "no Update here")
        app.scrollUntilHittable(update)
        update.tap()
        XCTAssertTrue(app.element("clientMode.header").waitToExist(timeout: 15), "client mode did not open")
        XCTAssertFalse(app.tabBars.firstMatch.isHittable, "her app is reachable while the client holds the iPhone")
    }
}
