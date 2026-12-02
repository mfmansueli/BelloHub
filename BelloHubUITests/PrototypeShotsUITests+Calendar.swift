//
//  PrototypeShotsUITests+Calendar.swift
//  BelloHubUITests
//

import XCTest

/// AG: the calendar, its menu, blocked time and the days with nothing.
extension PrototypeShotsUITests {
    private static let calendar = ["-uiSeed", "clients", "-uiCalendar", "-uiTab", "calendar"]

    func walkCalendar() {
        walk(Self.calendar + ["-uiCalendarVisits"]) { screen in
            screen.waits("calendar.modePicker")
            screen.shot("AG-01", screen.app.calendarVisits.firstMatch, named: "a visit")
            screen.tap("calendar.moreMenu")
            screen.shot("AG-03", "calendar.blockListButton")
            screen.tapAway(dy: 0.84)
            screen.waits("calendar.modePicker")
            screen.tap("calendar.monthButton")
            screen.shot("AG-04", screen.app.datePickers.firstMatch, named: "month")
            screen.tapAway(dy: 0.84)
            screen.waits("calendar.modePicker")
            screen.segment("calendar.modePicker", 1)
            screen.shot("AG-05", "calendar.week.dayViewButton")
            screen.segment("calendar.modePicker", 0)
            screen.shot("AG-01", screen.app.calendarVisits.firstMatch, named: "a visit")
            screen.app.swipeCalendar(forward: true)
            screen.strayed()
            screen.shot("AG-02", prefix: "calendar.visit.remember")
        }
        walk(Self.calendar + ["-uiCalendarVisits"]) { screen in
            guard screen.waits("calendar.modePicker"), screen.app.calendarVisits.firstMatch.waitToExist(timeout: 10)
            else { return }
            let visit = screen.app.firstCalendarVisitOnScreen
            screen.app.bringClearOfCalendarHeader(visit)
            guard screen.hold(visit, named: "the visit of AG-06") else { return }
            let item = screen.app.menuItem("calendar.visit.menu.reschedule", englishLabel: "Remarcar")
            screen.shot("AG-06", item, named: "the visit's menu")
        }
        walk(Self.calendar + ["-uiCalendarVisits"]) { screen in
            screen.waits("calendar.modePicker")
            screen.menu("calendar.weekGlanceButton", "Esta semana", from: "calendar.moreMenu")
            screen.shot("AG-07", "weekGlance.subtitle")
            screen.tap("weekGlance.nextWeek")
            screen.shot("AG-18", "weekGlance.subtitle")
            screen.tap("weekGlance.previousWeek")
            screen.parts("AG-19", "AG-20")
        }
        walk(Self.more + ["-uiTimeZoneNotice", "-uiTab", "calendar"], environment: ["TZ": "Europe/Rome"]) { screen in
            screen.shot("AG-16", "calendar.timeZoneNotice", timeout: 15)
            screen.peek("AG-17", "calendar.timeZoneNotice", away: 0.9)
        }
    }

    func walkBlockedTime() {
        walk(Self.calendar) { screen in
            screen.waits("calendar.modePicker")
            screen.menu("calendar.blockListButton", "Horários bloqueados", from: "calendar.moreMenu")
            screen.shot("AG-11", "blockList.empty")
        }
        walk(Self.calendar) { screen in
            screen.waits("calendar.modePicker")
            screen.menu("calendar.blockTimeButton", "Bloquear horário", from: "calendar.moreMenu")
            screen.shot("AG-08", "blockTime.saveButton")
            screen.scrolled("AG-21")
            screen.peek("AG-22", "blockTime.reasonMenu")
            screen.segment("blockTime.scopePicker", 1)
            screen.shot("AG-23", "blockTime.saveButton")
            screen.segment("blockTime.scopePicker", 0)
            screen.tap("blockTime.saveButton")
            screen.shot("AG-09", "blockTime.done")
            screen.tap("blockTime.done.backButton")
            screen.waits("calendar.modePicker")
            screen.menu("calendar.blockListButton", "Horários bloqueados", from: "calendar.moreMenu")
            screen.shot("AG-10", "blockList.row.0")
            screen.tap("blockList.row.0")
            screen.shot("AG-12", "blockTime.removeButton")
            screen.tap("blockTime.removeButton")
            screen.shot("AG-13", "calendar.block.removeConfirm")
        }
    }

    func walkEmptyDays() {
        walk(Self.more + ["-uiTab", "calendar"]) { screen in
            screen.waits("calendar.modePicker")
            let working = SeedWorkingDays.next(working: true).offset
            for _ in 0..<working { screen.app.swipeCalendar(forward: true) }
            screen.strayed()
            screen.shot("AG-14", "calendar.linkCard")
            let off = SeedWorkingDays.next(working: false, after: working).offset
            for _ in 0..<(off - working) { screen.app.swipeCalendar(forward: true) }
            screen.strayed()
            screen.shot("AG-15", "calendar.dayOff")
        }
    }
}
