//
//  ClientVisitAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the client-visit screens built in W3 to W6 that no other audit suite opens: the health
/// answer's Keep on record sheet, an About list sheet (allergies), Edit appointment with Date and time (D338), the
/// Before you start card, Alerts' To finish, the dictation (Listening, heard nothing, Check what I understood) and the
/// visit form. At the largest text size in English and Arabic, with the checks every audit suite runs.
/// Organizing is not audited: it shows only while the scripted voice structures the words, under a second.
@MainActor
final class ClientVisitAuditUITests: XCTestCase {
    /// Lean by design (W8): the largest text size, in English and Arabic (right to left), one test per screen group.
    /// `TEST_RUNNER_AUDIT_LOCALES` still narrows or widens it.
    private static let locales = ProcessInfo.processInfo.environment["AUDIT_LOCALES"]?
        .split(separator: ",").map(String.init) ?? ["en", "ar"]
    /// `HealthFormUITestSeeding.adultFormID`.
    private static let adultFormID = "C0FFEE00-0000-4000-8000-00000000B001"
    private static let treatmentFlow = [
        "-uiSeed", "clientWithHealth", "-uiRoute", "treatmentFlow", "-uiTreatmentFlow", "-uiCamera", "scripted"
    ]

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testRecordAndAppointmentAtLargestSize() throws {
        try auditRecordAndAppointment(largestText: true)
    }

    func testVisitAtLargestSize() throws {
        try auditVisit(largestText: true)
    }

    // MARK: - Walks

    private func auditRecordAndAppointment(largestText: Bool) throws {
        for locale in Self.locales {
            let tag = AuditRun.tag(locale: locale, largestText: largestText)
            try auditKeepOnRecord(locale: locale, largestText: largestText, tag: tag)
            try auditAboutList(locale: locale, largestText: largestText, tag: tag)
            try auditEditAppointment(locale: locale, largestText: largestText, tag: tag)
            try auditBeforeYouStart(locale: locale, largestText: largestText, tag: tag)
            try auditToFinish(locale: locale, largestText: largestText, tag: tag)
        }
    }

    private func auditVisit(largestText: Bool) throws {
        for locale in Self.locales {
            let tag = AuditRun.tag(locale: locale, largestText: largestText)
            try auditVisitForm(locale: locale, largestText: largestText, tag: tag)
            try auditDictation(locale: locale, largestText: largestText, tag: tag)
        }
    }

    /// The health answer of an adult, then Keep on record from its allergies (CV-RE1, CV-RE3).
    private func auditKeepOnRecord(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedForUITests(
            locale: locale, largestText: largestText,
            arguments: ["-uiSeed", "clientWithHealth", "-uiRecords", "-uiHealthForms"]
        )
        app.openClientsTab()
        let client = app.clientRows.firstMatch
        XCTAssertTrue(client.waitToExist(timeout: 15), "\(tag) client row")
        app.scrollAboveBottomBar(client)
        client.tap()
        XCTAssertTrue(app.element("clientProfile.name").waitToExist(timeout: 10), "\(tag) record")
        showSection(app, 3)
        let form = app.buttons["clientRecord.documents.form.\(Self.adultFormID)"]
        XCTAssertTrue(form.waitToExist(timeout: 5) || app.scrollUntilExists(form), "\(tag) health form row")
        app.scrollAboveBottomBar(form)
        form.tap()
        XCTAssertTrue(app.element("healthAnswer.header").waitToExist(timeout: 15), "\(tag) health answer")
        let keep = app.buttons["healthAnswer.keepAllergies"]
        XCTAssertTrue(keep.waitToExist(timeout: 5) || app.scrollUntilExists(keep), "\(tag) keep allergies")
        app.scrollAboveBottomBar(keep)
        keep.tap()
        XCTAssertTrue(app.element("keepOnRecord.sheet").waitToExist(timeout: 10), "\(tag) keep on record")
        try audit(app, "\(tag) keep on record")
        app.terminate()
    }

    /// An About list sheet: Marina's allergies on the boards' day (CV-SO3).
    private func auditAboutList(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedForUITests(
            locale: locale, largestText: largestText, arguments: XCUIApplication.boardArguments("line")
        )
        app.openBoardClient("Marina")
        showSection(app, 2)
        let allergies = app.buttons["clientProfile.knowledge.allergies"]
        XCTAssertTrue(allergies.waitToExist(timeout: 5) || app.scrollUntilExists(allergies), "\(tag) allergies row")
        app.scrollAboveBottomBar(allergies)
        allergies.tap()
        XCTAssertTrue(app.element("clientKnowledge.sheet.allergies").waitToExist(timeout: 10), "\(tag) list sheet")
        try audit(app, "\(tag) about list sheet")
        app.terminate()
    }

    /// Edit appointment, its top and its Date and time below (D338).
    private func auditEditAppointment(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedOnAppointments(locale: locale, largestText: largestText)
        app.tapButton("debugAppointments.upcoming")
        XCTAssertTrue(app.buttons["appointment.editButton"].waitToExist(timeout: 20), "\(tag) appointment")
        app.tapButton("appointment.editButton")
        XCTAssertTrue(app.element("appointmentEdit.form").waitToExist(timeout: 8), "\(tag) edit appointment")
        try audit(app, "\(tag) edit appointment")
        app.swipeUp()
        try audit(app, "\(tag) edit appointment, date and time")
        app.swipeUp()
        try audit(app, "\(tag) edit appointment, lower half")
        app.terminate()
    }

    /// The Before you start card of Renata's visit, with the note she wrote on the booking page (CV-AN1).
    private func auditBeforeYouStart(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedForUITests(
            locale: locale, largestText: largestText,
            arguments: XCUIApplication.boardArguments("plain", ["-uiBeforeYouStart"])
        )
        let visit = app.buttons["home.visit.\(XCUIApplication.BoardSeed.renataVisit)"]
        XCTAssertTrue(visit.waitToExist(timeout: 20) || app.scrollUntilExists(visit), "\(tag) Renata's visit")
        app.scrollAboveBottomBar(visit)
        visit.tap()
        let card = app.element("appointment.beforeYouStart")
        XCTAssertTrue(card.waitToExist(timeout: 10) || app.scrollUntilExists(card), "\(tag) before you start")
        app.bringIntoView(card)
        try audit(app, "\(tag) before you start")
        app.terminate()
    }

    /// Alerts with a visit still to close on top (To finish, CV-EN1), above To send.
    private func auditToFinish(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedForUITests(
            locale: locale, largestText: largestText,
            arguments: ["-uiSeed", "onboarded", "-uiTab", "alerts", "-uiSendQueue", "-uiHome", "-uiVisitToClose"]
        )
        let toFinish = app.element(withPrefix: "toClose.visit.")
        XCTAssertTrue(toFinish.waitToExist(timeout: 10) || app.scrollUntilExists(toFinish), "\(tag) to finish")
        app.bringIntoView(toFinish)
        try audit(app, "\(tag) to finish")
        app.terminate()
    }

    /// The visit form of Marina's visit, opened from the appointment (Register), top and lower half.
    private func auditVisitForm(locale: String, largestText: Bool, tag: String) throws {
        let app = XCUIApplication.launchedForUITests(
            locale: locale, largestText: largestText, arguments: XCUIApplication.boardArguments("plain")
        )
        let next = app.buttons["home.next.open"]
        XCTAssertTrue(next.waitToExist(timeout: 20), "\(tag) next visit")
        next.tap()
        let register = app.buttons["appointment.registerVisitButton"]
        XCTAssertTrue(register.waitToExist(timeout: 10) || app.scrollUntilExists(register), "\(tag) register")
        app.scrollAboveBottomBar(register)
        register.tap()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 20), "\(tag) visit form")
        try audit(app, "\(tag) visit form")
        app.swipeUp()
        try audit(app, "\(tag) visit form, lower half")
        app.swipeUp()
        try audit(app, "\(tag) visit form, end")
        app.terminate()
    }

    /// Listening and heard nothing (`-uiVoice silent`), then Check what I understood (`-uiVoice scripted`).
    private func auditDictation(locale: String, largestText: Bool, tag: String) throws {
        var app = launchedOnVisitForm(voice: "silent", locale: locale, largestText: largestText)
        app.tapButton("treatmentFlow.register.voiceButton")
        XCTAssertTrue(app.element("treatmentFlow.listening.transcript").waitToExist(timeout: 10), "\(tag) listening")
        try audit(app, "\(tag) listening")
        app.tapButton("treatmentFlow.listening.finishButton")
        XCTAssertTrue(app.element("treatmentFlow.listening.heardNothing").waitToExist(timeout: 10),
                      "\(tag) heard nothing")
        try audit(app, "\(tag) heard nothing")
        app.terminate()

        app = launchedOnVisitForm(voice: "scripted", locale: locale, largestText: largestText)
        app.tapButton("treatmentFlow.register.voiceButton")
        app.tapButton("treatmentFlow.listening.finishButton")
        XCTAssertTrue(app.element("treatmentFlow.review").waitToExist(timeout: 20), "\(tag) check what I understood")
        try audit(app, "\(tag) check what I understood")
        app.swipeUp()
        try audit(app, "\(tag) check what I understood, lower half")
        app.terminate()
    }

    // MARK: - Helpers

    private func launchedOnVisitForm(voice: String, locale: String, largestText: Bool) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(
            locale: locale, largestText: largestText, arguments: Self.treatmentFlow + ["-uiVoice", voice]
        )
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30), "no visit form")
        return app
    }

    /// One of the record's sections (0 Visits, 1 Photos, 2 About, 3 Documents), its picker brought into view first.
    private func showSection(_ app: XCUIApplication, _ index: Int) {
        let sections = app.element("clientRecord.sections")
        if app.scrollUntilExists(sections, limit: 6) { app.bringIntoView(sections) }
        app.chooseSegment("clientRecord.sections", index: index)
    }

    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        try app.auditAccessibility(screen)
    }
}
