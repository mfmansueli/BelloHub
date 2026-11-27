//
//  CalendarAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the calendar screens (day, week, week glance, new appointment, reschedule, block time), in
/// several localizations, at the default size and at AX5. Slow, so it runs in the Full plan and is skipped by UISmoke.
/// Each screen must render without clipped text and with spoken descriptions in `ar` and at the largest text size.
@MainActor
final class CalendarAuditUITests: XCTestCase {
    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh ...` narrows the run to some localizations while iterating.
    private static let locales = AuditRun.locales

    override func setUp() async throws {
        continueAfterFailure = true
    }

    func testCalendarAtDefaultSize() throws {
        try auditCalendar(largestText: false)
    }

    func testCalendarAtLargestSize() throws {
        try auditCalendar(largestText: true)
    }

    // MARK: - Walk

    private func auditCalendar(largestText: Bool) throws {
        for locale in Self.locales {
            let app = XCUIApplication.launchedForUITests(
                locale: locale, largestText: largestText,
                arguments: ["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits"]
            )
            let tag = "\(locale)\(largestText ? " AX5" : "")"
            app.openCalendarTab()
            XCTAssertTrue(app.calendarVisits.firstMatch.waitForExistence(timeout: 10), "\(tag) day has visits")
            // At AX5 in English the date row once made the tab ~90 pt wider than the iPhone (Next half off screen).
            let next = app.buttons["calendar.nextButton"]
            XCTAssertTrue(app.windows.firstMatch.frame.contains(next.frame), "\(tag) Next lies on the screen")
            try audit(app, "\(tag) day")
            try auditWeek(app, tag: tag, largestText: largestText)
            try auditWeekGlance(app, tag: tag)
            try auditNewAppointment(app, tag: tag)
            try auditReschedule(app, tag: tag)
            try auditBlockTime(app, tag: tag)
            app.terminate()
        }
    }

    private func auditWeek(_ app: XCUIApplication, tag: String, largestText: Bool) throws {
        let modes = app.segmentedControls["calendar.modePicker"]
        XCTAssertTrue(modes.waitForExistence(timeout: 5), "\(tag) mode picker")
        // The segments come in the picker's order (Day, Week) in every language: in Arabic Day is drawn on the right
        // but is still element 0. Swapping them for right-to-left left `ar` on the week after this step, so the
        // reschedule step long-pressed a row of the week (docs/agent-notes/w4-calfix.md).
        modes.buttons.element(boundBy: 1).tap()
        // At accessibility sizes the week is a list of days, so today's visit may be below the fold.
        var scrolls = 0
        while !app.calendarVisits.firstMatch.waitForExistence(timeout: 2), scrolls < 8 {
            app.dragContentUp()
            scrolls += 1
        }
        XCTAssertTrue(app.calendarVisits.firstMatch.exists, "\(tag) week has visits")
        if largestText {
            // The list that replaces the grid keeps the grid's menu: a long press still offers Reschedule. Before the
            // audit, because the clipped-text audit changes the text size and the list is rebuilt for a moment after.
            app.chooseVisitMenuItem(
                "calendar.visit.menu.reschedule", englishLabel: "Reschedule", on: app.calendarVisits.firstMatch
            )
            XCTAssertTrue(app.element("reschedule.visit").waitForExistence(timeout: 5), "\(tag) week reschedule")
            app.tapButton("reschedule.closeButton")
            XCTAssertTrue(app.calendarVisits.firstMatch.waitForExistence(timeout: 5), "\(tag) back on the week")
        }
        try audit(app, "\(tag) week")
        modes.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.element("calendar.modePicker").waitForExistence(timeout: 5))
    }

    private func auditWeekGlance(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("calendar.weekGlanceButton")
        XCTAssertTrue(app.element("weekGlance.subtitle").waitForExistence(timeout: 10), "\(tag) week glance")
        XCTAssertTrue(app.element("weekGlance.tile.leftToday").waitForExistence(timeout: 10), "\(tag) week glance data")
        try audit(app, "\(tag) week glance")
        app.swipeUp()
        try audit(app, "\(tag) week glance, lower half")
        app.goBack()
        XCTAssertTrue(app.element("calendar.modePicker").waitForExistence(timeout: 5))
    }

    private func auditNewAppointment(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("calendar.newButton")
        let confirm = app.element("newAppointment.confirmButton")
        XCTAssertTrue(confirm.waitForExistence(timeout: 5), "\(tag) new appointment")
        try audit(app, "\(tag) new appointment")
        app.tapButton("newAppointment.client.0")
        app.swipeUp()
        try audit(app, "\(tag) new appointment, lower half")
        app.tapButton("newAppointment.cancelButton")
        // The chosen client is a change, so Cancel asks before dropping it (TS-02's discard question). Without this
        // tap the sheet stayed up and the reschedule step long-pressed a visit under it (Full run 2026-11-27).
        app.tapButton("newAppointment.discardButton")
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 5), "\(tag) new appointment closed")
        XCTAssertTrue(app.element("calendar.modePicker").waitForExistence(timeout: 5))
    }

    private func auditReschedule(_ app: XCUIApplication, tag: String) throws {
        let visit = app.calendarVisits.firstMatch
        // The list of the day (accessibility sizes) may have been scrolled by the earlier steps.
        var scrolls = 0
        while !visit.waitForExistence(timeout: 2), scrolls < 4 {
            app.swipeDown()
            scrolls += 1
        }
        XCTAssertTrue(visit.exists, "\(tag) a visit to reschedule")
        if !visit.isHittable { app.swipeUp() }
        app.chooseVisitMenuItem("calendar.visit.menu.reschedule", englishLabel: "Reschedule", on: visit)
        XCTAssertTrue(app.element("reschedule.visit").waitForExistence(timeout: 5), "\(tag) reschedule")
        try audit(app, "\(tag) reschedule")
        app.tapButton("reschedule.closeButton")
        XCTAssertTrue(app.element("calendar.modePicker").waitForExistence(timeout: 5))
    }

    private func auditBlockTime(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("calendar.moreMenu")
        app.tapButton("calendar.blockTimeButton")
        XCTAssertTrue(app.element("blockTime.saveButton").waitForExistence(timeout: 5), "\(tag) block time")
        try audit(app, "\(tag) block time")
        let scope = app.segmentedControls["blockTime.scopePicker"]
        XCTAssertTrue(scope.waitForExistence(timeout: 5), "\(tag) scope picker")
        scope.buttons.element(boundBy: 1).tap()
        app.swipeUp()
        try audit(app, "\(tag) block time, lower half")
        app.tapButton("blockTime.cancelButton")
        XCTAssertTrue(app.element("calendar.modePicker").waitForExistence(timeout: 5))
    }

    /// Every audit type but pixel contrast and the sweeps (`XCUIApplication.auditAccessibility`). Also left: the
    /// clipped lines of a block on the timeline, which has the height of the visit, so its lines truncate by design;
    /// the whole text is the block's VoiceOver label, and at accessibility sizes the screens show lists instead of the
    /// timeline. The week grid's blocks answer in 24 pt, with the 44 pt week list one tap away (`ReachSize.grid`).
    private func audit(_ app: XCUIApplication, _ screen: String) throws {
        var options = AuditOptions()
        options.reachByPrefix = ["calendar.visit.": .grid]
        options.exceptions.custom = { kind, element in
            kind == .clipped && Self.isInsideTimelineBlock(element, in: app)
        }
        try app.auditAccessibility(screen, options)
    }

    private static func isInsideTimelineBlock(_ element: AuditedElement, in app: XCUIApplication) -> Bool {
        guard element.type == .staticText, !element.frame.isEmpty else { return false }
        return app.calendarVisits.allElementsBoundByIndex.contains { $0.frame.contains(element.frame) }
    }
}
