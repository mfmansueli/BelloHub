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
        // F13: one card, Before you start; a first visit has nothing to read yet, so it leads with what to ask.
        XCTAssertTrue(app.element("appointment.beforeYouStart").waitToExist(timeout: 10), "no Before you start")
        XCTAssertFalse(app.element("appointment.beforeVisit.important").exists, "an empty Important to know")
        // She has not confirmed yet, so the pill says that; a confirmed first visit has no pill (AppointmentChips).
        XCTAssertTrue(app.staticTexts["appointment.statusChip"].exists, "the visit does not say how it stands")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["appointment.healthLink"]), "no way into Health and consents")
        XCTAssertFalse(app.element("appointment.healthFormNext").exists, "the health form is offered twice")
    }

    /// F13, CV-AN1, CV-NT12 (D310, D315): the note for the visit is in Before you start, with "Written by the client"
    /// when she wrote it on the booking page, and Home's summary of the next visit carries the professional's own note.
    func testTheNoteForTheVisitIsReadBeforeIt() {
        let app = XCUIApplication.launchedForUITests(
            locale: "pt-BR", arguments: XCUIApplication.boardArguments("plain", ["-uiBeforeYouStart"])
        )
        let note = app.element("home.next.note")
        XCTAssertTrue(note.waitToExist(timeout: 15), "no note on Home's summary")
        XCTAssertTrue(note.label.contains("peeling"), note.label)
        let first = app.buttons["home.visit.\(XCUIApplication.BoardSeed.renataVisit)"]
        XCTAssertTrue(app.scrollUntilExists(first), "no first visit on Home")
        app.bringIntoView(first)
        first.tap()
        let visitNote = app.element("appointment.beforeVisit.note")
        XCTAssertTrue(visitNote.waitToExist(timeout: 10) || app.scrollUntilExists(visitNote), "no note in the card")
        XCTAssertTrue(visitNote.label.contains("primeira vez"), visitNote.label)
        XCTAssertTrue(app.element("appointment.care.health").exists, "a first visit does not ask for the health form")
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

}
