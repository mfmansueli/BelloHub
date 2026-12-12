//
//  CalendarAuditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Accessibility audit of the calendar screens (day, week, week glance, new appointment, reschedule, block time), in
/// several localizations, at the default size and at AX5. Slow, so it runs in the Audit plan and is skipped by UISmoke.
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
            XCTAssertTrue(app.calendarVisits.firstMatch.waitToExist(timeout: 10), "\(tag) day has visits")
            // At AX5 in English the old date row once made the tab ~90 pt wider than the iPhone (w4-calfix): the
            // header's widest part, the mode control, must lie on the screen.
            let mode = app.element("calendar.modePicker")
            XCTAssertTrue(app.windows.firstMatch.frame.contains(mode.frame), "\(tag) Day and Week lie on the screen")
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
        XCTAssertNotNil(app.segmentedChoiceForm("calendar.modePicker"), "\(tag) mode picker")
        // The segments come in the picker's order (Day, Week) in every language: in Arabic Day is drawn on the right
        // but is still element 0. Swapping them for right-to-left left `ar` on the week after this step, so the
        // reschedule step long-pressed a row of the week (docs/agent-notes/w4-calfix.md). At the accessibility sizes
        // the choice is the menu row, whose items come in the same order (SEG-1).
        app.chooseSegment("calendar.modePicker", index: 1)
        // At accessibility sizes the week is a list of days, so today's visit may be below the fold.
        var scrolls = 0
        while !app.calendarVisits.firstMatch.waitToExist(timeout: 2), scrolls < 8 {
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
            XCTAssertTrue(app.element("appointmentEdit.form").waitToExist(timeout: 5), "\(tag) week reschedule")
            app.tapButton("appointmentEdit.cancelButton")
            XCTAssertTrue(app.calendarVisits.firstMatch.waitToExist(timeout: 5), "\(tag) back on the week")
        }
        try audit(app, "\(tag) week")
        app.chooseSegment("calendar.modePicker", index: 0)
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 5))
    }

    private func auditWeekGlance(_ app: XCUIApplication, tag: String) throws {
        app.chooseMenuItem(
            "calendar.weekGlanceButton", englishLabel: "This week", from: "calendar.moreMenu",
            opens: app.element("weekGlance.subtitle"), timeout: 10
        )
        XCTAssertTrue(app.element("weekGlance.tile.leftToday").waitToExist(timeout: 10), "\(tag) week glance data")
        try audit(app, "\(tag) week glance")
        app.swipeUp()
        try audit(app, "\(tag) week glance, lower half")
        app.goBack()
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 5))
    }

    private func auditNewAppointment(_ app: XCUIApplication, tag: String) throws {
        app.tapButton("calendar.newButton")
        let confirm = app.element("newAppointment.confirmButton")
        XCTAssertTrue(confirm.waitToExist(timeout: 5), "\(tag) new appointment")
        try audit(app, "\(tag) new appointment")
        app.choose("newAppointment.client.0", from: "newAppointment.clientRow")
        app.swipeUp()
        try audit(app, "\(tag) new appointment, lower half")
        app.tapButton("newAppointment.cancelButton")
        // The chosen client is a change, so Cancel asks before dropping it (TS-02's discard question). Without this
        // tap the sheet stayed up and the reschedule step long-pressed a visit under it (Full run 2026-11-27).
        app.tapButton("newAppointment.discardButton")
        XCTAssertTrue(confirm.waitToVanish(timeout: 5), "\(tag) new appointment closed")
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 5))
    }

    private func auditReschedule(_ app: XCUIApplication, tag: String) throws {
        let visit = app.calendarVisits.firstMatch
        // The list of the day (accessibility sizes) may have been scrolled by the earlier steps.
        var scrolls = 0
        while !visit.waitToExist(timeout: 2), scrolls < 4 {
            app.swipeDown()
            scrolls += 1
        }
        XCTAssertTrue(visit.exists, "\(tag) a visit to reschedule")
        if !visit.isHittable { app.swipeUp() }
        app.chooseVisitMenuItem("calendar.visit.menu.reschedule", englishLabel: "Reschedule", on: visit)
        XCTAssertTrue(app.element("appointmentEdit.form").waitToExist(timeout: 5), "\(tag) reschedule")
        try audit(app, "\(tag) reschedule")
        app.tapButton("appointmentEdit.cancelButton")
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 5))
    }

    private func auditBlockTime(_ app: XCUIApplication, tag: String) throws {
        app.chooseMenuItem(
            "calendar.blockTimeButton", englishLabel: "Block time", from: "calendar.moreMenu",
            opens: app.element("blockTime.saveButton")
        )
        try audit(app, "\(tag) block time")
        XCTAssertNotNil(app.segmentedChoiceForm("blockTime.scopePicker"), "\(tag) scope picker")
        // At the largest sizes the scope sits under the day chips, below the sheet's first screen; the drag starts
        // mid-screen, on the content, since the pinned Block time bar does not scroll.
        // Brought into view whatever its form: the grid is one adjustable element, not a button.
        _ = app.scrollUntilVisible(app.element("blockTime.scopePicker"), limit: 6)
        app.chooseSegment("blockTime.scopePicker", index: 1)
        app.swipeUp()
        try audit(app, "\(tag) block time, lower half")
        app.tapButton("blockTime.cancelButton")
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 5))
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
