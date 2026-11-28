//
//  CalendarUITests.swift
//  BelloHubUITests
//

import XCTest

/// The calendar flow: tap a free hour, book an appointment for a client, move it from its menu and see it in the
/// calendar. `-uiCalendar` gives her a working week of every day from 09:00 to 18:00, so there is a free hour whatever
/// time the test runs.
@MainActor
final class CalendarUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testBookFromAFreeHourThenRescheduleIt() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "clients", "-uiCalendar", "-uiInbox", "fixtures"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        app.openCalendarTab()
        XCTAssertFalse(app.calendarVisits.firstMatch.exists, "the calendar should start empty")

        // Tap a free hour: New appointment opens on that time.
        let slot = app.firstTappableSlot()
        XCTAssertNotNil(slot, "no free hour could be tapped")
        slot?.tap()
        XCTAssertTrue(app.element("newAppointment.confirmButton").waitToExist(timeout: 5))

        // Choose the first client and the first service, then book. A time that already passed only warns.
        app.choose("newAppointment.client.0", from: "newAppointment.clientRow")
        app.choose("newAppointment.service.0", from: "newAppointment.serviceRow")
        let confirm = app.buttons["newAppointment.confirmButton"]
        confirm.tap()

        // She sees the booking confirmation view with details and action buttons, then taps Done:
        XCTAssertTrue(app.element("newAppointment.booked.title").waitToExist(timeout: 5))
        app.swipeUp()
        XCTAssertTrue(app.buttons["newAppointment.booked.whatsAppButton"].exists)
        XCTAssertTrue(app.buttons["newAppointment.booked.smsButton"].exists)
        app.tapButton("newAppointment.booked.doneButton")

        // She is back on the calendar and the appointment is there.
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 5))
        let visit = app.calendarVisits.firstMatch
        XCTAssertTrue(visit.waitToExist(timeout: 5), "the booked appointment is not in the calendar")
        let bookedLabel = visit.label
        XCTAssertFalse(bookedLabel.isEmpty, "the appointment has no spoken description")
        // CP-04: today has a visit now, so the empty-day line gives way to the free-hour hint.
        XCTAssertTrue(app.element("calendar.day.freeHourHint").waitToExist(timeout: 5), "no free-hour hint")
        XCTAssertFalse(app.element("calendar.day.empty").exists)

        // Move it from its menu: pick the last free time offered.
        app.chooseVisitMenuItem("calendar.visit.menu.reschedule", englishLabel: "Reschedule", on: visit)
        XCTAssertTrue(app.element("reschedule.visit").waitToExist(timeout: 5))
        let times = app.chips(prefix: "reschedule.slot.")
        XCTAssertFalse(times.isEmpty, "no free time to move the appointment to")
        times.last?.tap()
        let move = app.buttons["reschedule.confirmButton"]
        XCTAssertTrue(move.waitToExist(timeout: 5))
        XCTAssertTrue(move.isEnabled, "the new time was not accepted")
        move.tap()
        XCTAssertTrue(app.element("reschedule.done").waitToExist(timeout: 5), "the move was not confirmed")
        app.tapButton("reschedule.done.backButton")

        // It is still in her calendar: today if the new time is today, otherwise the next day.
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 5))
        if !app.calendarVisits.firstMatch.waitToExist(timeout: 3) {
            app.tapButton("calendar.nextButton")
        }
        XCTAssertTrue(app.calendarVisits.firstMatch.waitToExist(timeout: 5), "the moved appointment is gone")
        XCTAssertEqual(app.calendarVisits.count, 1)
    }

    /// AX-F1: the week grid's blocks answer in at least 24 pt on both sides (F1-02, WCAG 2.5.8), visits that overlap
    /// included, and the toolbar's way to This week is a word, not a lone sparkle.
    /// WORK-25 and D108 rule 7: a day with no visits offers "Add an appointment" as a button (an action, not a chip),
    /// and it opens New appointment on that day.
    func testAnEmptyDayOffersAddThatOpensNewAppointment() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        app.openCalendarTab()
        let add = app.buttons["calendar.day.addButton"]
        XCTAssertTrue(add.waitToExist(timeout: 5), "an empty day has no Add an appointment")
        // The day opens at its first hour (or an hour before now), so the button sits above, under the pinned header:
        // drag the schedule down to its top.
        let strip = app.element(withPrefix: "calendar.stripDay.")
        for _ in 0..<6 where add.frame.minY < strip.frame.maxY {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85)))
        }
        XCTAssertGreaterThanOrEqual(add.frame.minY, strip.frame.maxY, "Add an appointment stays under the header")
        add.tap()
        XCTAssertTrue(
            app.element("newAppointment.confirmButton").waitToExist(timeout: 5), "New appointment did not open"
        )
    }

    func testWeekBlocksAreAtLeast24PointsAndThisWeekHasATitle() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits"]
        )
        app.openCalendarTab()
        XCTAssertTrue(app.calendarVisits.firstMatch.waitToExist(timeout: 10), "the day has visits")
        let weekGlance = app.buttons["calendar.weekGlanceButton"]
        XCTAssertTrue(weekGlance.waitToExist(timeout: 5))
        XCTAssertFalse(weekGlance.label.isEmpty, "This week has no name")
        let modes = app.segmentedControls["calendar.modePicker"]
        XCTAssertTrue(modes.waitToExist(timeout: 5))
        modes.buttons.element(boundBy: 1).tap()
        XCTAssertTrue(app.calendarVisits.firstMatch.waitToExist(timeout: 5), "the week has visits")
        // Half a point of slack: the frames come back in floating point (23.999...), as the audit's 1 pt allows.
        for block in app.calendarVisits.allElementsBoundByIndex where block.exists {
            XCTAssertGreaterThanOrEqual(block.frame.width, 23.5, "\(block.identifier) is too narrow")
            XCTAssertGreaterThanOrEqual(block.frame.height, 23.5, "\(block.identifier) is too short")
        }
    }

    /// WORK-05: with every service switched off, New appointment is not a dead end. "Open Services" opens them in the
    /// sheet; a service switched on there is offered as soon as she is back.
    /// WORK-13: a block she made is listed, opens to change and can be removed from the list.
    func testABlockIsListedOpenedAndRemoved() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clients", "-uiCalendar"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        app.openCalendarTab()

        app.tapButton("calendar.moreMenu")
        app.tapButton("calendar.blockTimeButton")
        XCTAssertTrue(app.element("blockTime.saveButton").waitToExist(timeout: 5))
        app.tapButton("blockTime.saveButton")
        XCTAssertTrue(app.element("blockTime.done").waitToExist(timeout: 8), "the block was not saved")
        app.tapButton("blockTime.done.backButton")

        app.tapButton("calendar.moreMenu")
        app.tapButton("calendar.blockListButton")
        XCTAssertTrue(app.element("blockList.row.0").waitToExist(timeout: 8), "the block is not listed")
        app.tapButton("blockList.row.0")
        XCTAssertTrue(app.element("blockTime.removeButton").waitToExist(timeout: 8), "the block did not open")
        app.tapButton("blockTime.removeButton")
        app.tapButton("calendar.block.removeConfirm")
        XCTAssertTrue(app.element("blockTime.removed").waitToExist(timeout: 8))
        app.tapButton("blockTime.removed.doneButton")
        XCTAssertTrue(app.element("blockList.empty").waitToExist(timeout: 8), "the list still shows the block")
    }

    /// No service switched on: New appointment says so and leads to Services, where one is switched on; back on the
    /// form the pushed service list offers it (D108). The empty list itself offers New service.
    func testNoActiveServicesOpensServicesFromNewAppointment() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "clients", "-uiCalendar", "-uiNoActiveServices"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        app.openCalendarTab()
        let slot = app.firstTappableSlot()
        XCTAssertNotNil(slot, "no free hour could be tapped")
        slot?.tap()
        XCTAssertTrue(app.element("newAppointment.service.none").waitToExist(timeout: 5))
        app.tapButton("newAppointment.serviceRow")
        let empty = app.element("newAppointment.service.empty")
        XCTAssertTrue(empty.waitToExist(timeout: 5), "the empty service list")
        XCTAssertFalse(app.buttons["newAppointment.service.0"].exists, "a switched-off service was offered")
        XCTAssertTrue(empty.buttons.firstMatch.exists, "no New service on the empty list")
        app.navigationBars.buttons.firstMatch.tap()

        app.swipeUp()
        app.tapButton("newAppointment.service.openButton")
        let row = app.element(withPrefix: "services.row.")
        XCTAssertTrue(row.waitToExist(timeout: 5), "Services did not open")
        row.swipeLeft()
        let switchOn = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "services.activeAction."))
            .firstMatch
        XCTAssertTrue(switchOn.waitToExist(timeout: 5), "no switch-on action on the service")
        switchOn.tap()
        app.tapButton("newAppointment.services.doneButton")

        XCTAssertTrue(app.element("newAppointment.service.none").waitToVanish(timeout: 5))
        app.swipeDown()
        app.choose("newAppointment.service.0", from: "newAppointment.serviceRow")
    }

    // MARK: - Business time zone (fix-reschedule-day)

    /// The phone twelve hours ahead of her business (São Paulo), as an iPhone in Japan for a Brazilian business (Italy
    /// is five hours ahead: the same defect). The calendar is the tab on screen at the first frame, as after an unlock,
    /// so it is built before her profile is read. A visit moved to a day must show under that day, and every visit
    /// under its own day.
    func testAMovedVisitShowsOnTheChosenDayWhenThePhoneIsAheadOfTheBusiness() {
        checkMovedVisitShowsOnTheChosenDay(phoneTimeZone: "Asia/Tokyo")
    }

    /// The phone seven hours behind her business.
    func testAMovedVisitShowsOnTheChosenDayWhenThePhoneIsBehindTheBusiness() {
        checkMovedVisitShowsOnTheChosenDay(phoneTimeZone: "Pacific/Honolulu")
    }

    // MARK: - Helpers

    private func checkMovedVisitShowsOnTheChosenDay(
        phoneTimeZone: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "clients", "-uiCalendar", "-uiCalendarVisits", "-uiTab", "calendar"],
            environment: ["TZ": phoneTimeZone]
        )
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 10), file: file, line: line)
        XCTAssertTrue(
            app.calendarVisits.firstMatch.waitToExist(timeout: 10), "no seeded visit today", file: file, line: line
        )
        assertVisitsAreUnderTheSelectedDay(app, file: file, line: line)

        // Move today's first visit to the third day offered, at its first free time.
        app.chooseVisitMenuItem(
            "calendar.visit.menu.reschedule", englishLabel: "Reschedule", on: app.calendarVisits.firstMatch
        )
        XCTAssertTrue(app.element("reschedule.visit").waitToExist(timeout: 5), file: file, line: line)
        let offeredDays = app.chips(prefix: "reschedule.day.")
        XCTAssertGreaterThan(offeredDays.count, 2, "too few days offered", file: file, line: line)
        offeredDays[2].tap()
        let times = app.chips(prefix: "reschedule.slot.")
        XCTAssertFalse(times.isEmpty, "the chosen day has no free time", file: file, line: line)
        times.first?.tap()
        app.tapButton("reschedule.confirmButton")
        let done = app.element("reschedule.done.time")
        XCTAssertTrue(done.waitToExist(timeout: 5), "the move was not confirmed", file: file, line: line)
        let chosenDay = Self.day(of: done.label)
        app.tapButton("reschedule.done.backButton")

        // Go to the day she chose, by its label in the calendar, and find the visit there.
        XCTAssertTrue(app.element("calendar.modePicker").waitToExist(timeout: 5), file: file, line: line)
        var steps = 0
        while selectedStripDay(app) != chosenDay, steps < 10 {
            app.tapButton("calendar.nextButton")
            steps += 1
        }
        XCTAssertEqual(
            selectedStripDay(app), chosenDay, "the calendar never reached the chosen day", file: file, line: line
        )
        let moved = app.calendarVisits.matching(NSPredicate(format: "label CONTAINS %@", chosenDay))
        XCTAssertTrue(
            moved.firstMatch.waitToExist(timeout: 5), "the visit moved to \(chosenDay) is not under that day",
            file: file, line: line
        )
        assertVisitsAreUnderTheSelectedDay(app, file: file, line: line)
    }

    /// "Tuesday, October 13, 9:00 AM" → "Tuesday, October 13": the day is everything before the time.
    private static func day(of dateTime: String) -> String {
        guard let comma = dateTime.range(of: ", ", options: .backwards) else { return dateTime }
        return String(dateTime[..<comma.lowerBound])
    }

    /// The spoken label of the day selected in the week strip ("Tuesday, October 13").
    private func selectedStripDay(_ app: XCUIApplication) -> String? {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'calendar.stripDay.' AND selected == true"))
            .allElementsBoundByIndex.first?.label
    }

    /// Every visit the day shows is spoken with that day's date: a calendar that cuts its days in another zone than
    /// the one its labels are written in shows Tuesday's visits under Monday.
    private func assertVisitsAreUnderTheSelectedDay(
        _ app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line
    ) {
        guard let day = selectedStripDay(app) else {
            XCTFail("no day is selected in the week strip", file: file, line: line)
            return
        }
        for visit in app.calendarVisits.allElementsBoundByIndex {
            XCTAssertTrue(visit.label.contains(day), "\(visit.label) is shown under \(day)", file: file, line: line)
        }
    }
}
