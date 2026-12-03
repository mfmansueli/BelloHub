//
//  HomeVisitUITests.swift
//  BelloHubUITests
//

import XCTest

/// D116: a home visit booked through her link (`-uiInbox homeVisit`: Bianca's confirmed booking half an hour from now,
/// at the client's home) says so on Home, on the visit and in the calendar, and the visit's message sheet offers
/// "Ask for the address" first. Dark, the way the owner reviews it.
@MainActor
final class HomeVisitUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAHomeVisitIsMarkedEverywhereAndAsksForTheAddress() throws {
        let app = try launchedWithBiancaNext()
        // The chip is part of the card's one element.
        let next = app.element("home.next.client")
        XCTAssertTrue(next.waitToExist(timeout: 5) && next.label.contains("Home visit"),
                      "Home's next visit has no Home visit chip: \(next.label)")
        keepScreenshot(app, named: "home-visit-home-dark")

        app.tapButton("home.next.open")
        XCTAssertTrue(app.element("appointment.detail").waitToExist(timeout: 10), "the visit did not open")
        let chip = app.staticTexts.matching(identifier: "appointment.homeVisitChip").firstMatch
        XCTAssertTrue(chip.waitToExist(timeout: 5), "the visit has no Home visit chip")
        XCTAssertEqual(chip.label, "Home visit")
        keepScreenshot(app, named: "home-visit-detail-dark")

        app.scrollToAndTap("appointment.messageButton")
        XCTAssertTrue(app.element("messageClient.form").waitToExist(timeout: 8), "the message sheet did not open")
        let replyRow = app.buttons["messageClient.replyRow"]
        XCTAssertTrue(replyRow.waitToExist(timeout: 5))
        XCTAssertTrue(replyRow.label.contains("Ask for the address"), "the sheet chose \(replyRow.label)")
        let preview = app.staticTexts["messageClient.preview"]
        XCTAssertTrue(preview.waitToExist(timeout: 5))
        XCTAssertTrue(preview.label.contains("Bianca") && preview.label.contains("address"), preview.label)
        keepScreenshot(app, named: "home-visit-message-dark")
        replyRow.tap()
        let ask = app.button(prefix: "messageClient.reply.", containing: "Ask for the address")
        XCTAssertTrue(ask.waitToExist(timeout: 5), "the reply is not on the list")
        keepScreenshot(app, named: "home-visit-replies-dark")
    }

    func testTheCalendarSaysAHomeVisitToVoiceOver() throws {
        let app = try launchedWithBiancaNext()
        app.openCalendarTab()
        let visit = app.calendarVisits.matching(NSPredicate(format: "label CONTAINS 'Bianca'")).firstMatch
        XCTAssertTrue(visit.waitToExist(timeout: 10), "Bianca's visit is not on today's calendar")
        XCTAssertTrue(visit.label.contains("Home visit"), visit.label)
        keepScreenshot(app, named: "home-visit-calendar-dark")
    }

    /// The chip and the ready message in Portuguese and German (the owner's review languages), dark.
    func testTheHomeVisitWordsInPortugueseAndGerman() throws {
        for locale in ["pt-BR", "de"] {
            let app = try launchedWithBiancaNext(locale: locale)
            app.tapButton("home.next.open")
            XCTAssertTrue(app.element("appointment.detail").waitToExist(timeout: 10), "the visit did not open")
            let chip = app.staticTexts.matching(identifier: "appointment.homeVisitChip").firstMatch
            XCTAssertTrue(chip.waitToExist(timeout: 5), "\(locale): no Home visit chip")
            // The chips sit under the client, the time and the service (9C), so the long pt-BR and de chips never share
            // a line with them.
            let top = app.buttons["appointment.clientRecordLink"]
            XCTAssertTrue(top.waitToExist(timeout: 5), "\(locale): no client on the visit's card")
            XCTAssertGreaterThanOrEqual(chip.frame.minY, top.frame.maxY, "\(locale): chips not under the words")
            keepScreenshot(app, named: "home-visit-detail-dark-\(locale)")
            app.scrollToAndTap("appointment.messageButton")
            XCTAssertTrue(app.element("messageClient.form").waitToExist(timeout: 8))
            XCTAssertTrue(app.staticTexts["messageClient.preview"].waitToExist(timeout: 5))
            keepScreenshot(app, named: "home-visit-message-dark-\(locale)")
            app.terminate()
        }
    }

    // MARK: - Helpers

    /// Home in `locale` (English by default) and dark with Bianca's home visit next. Skipped in the last 40 minutes
    /// before midnight in the business zone, when her visit would be tomorrow's.
    private func launchedWithBiancaNext(locale: String = "en") throws -> XCUIApplication {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        let minutes = calendar.component(.hour, from: Date()) * 60 + calendar.component(.minute, from: Date())
        if minutes >= 23 * 60 + 20 { throw XCTSkip("Bianca's visit would be tomorrow in São Paulo") }
        let app = XCUIApplication.launchedForUITests(
            locale: locale, arguments: ["-uiSeed", "onboarded", "-uiInbox", "homeVisit", "-uiDark"]
        )
        let next = app.element("home.next.client")
        XCTAssertTrue(next.waitToExist(timeout: 20), "the link booking did not reach Home")
        return app
    }
}
