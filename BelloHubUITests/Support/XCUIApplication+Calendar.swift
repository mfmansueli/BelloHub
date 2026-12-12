//
//  XCUIApplication+Calendar.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The Calendar tab is the third one in the system tab bar.
    @MainActor
    func openCalendarTab() {
        let tab = tab(2)
        XCTAssertTrue(tab.waitToExist(timeout: 5), "no Calendar tab")
        tab.tap()
        XCTAssertTrue(element("calendar.modePicker").waitToExist(timeout: 10), "the calendar did not open")
    }

    /// A visit is identified by `calendar.visit.<id>`; a test does not know the id, so it asks for the prefix. The
    /// menu of a visit uses `calendar.visit.menu.` and its "Remember" chip `calendar.visit.remember`, which are left
    /// out. The days on each side of the one shown are pages already drawn off screen (D118): `calendarVisitsOnScreen`
    /// keeps the shown day's.
    @MainActor
    var calendarVisits: XCUIElementQuery {
        descendants(matching: .any).matching(NSPredicate(
            format: "identifier BEGINSWITH 'calendar.visit.' AND NOT identifier BEGINSWITH 'calendar.visit.menu.'"
                + " AND identifier != 'calendar.visit.remember'"
        ))
    }

    /// The visits of the page on screen.
    @MainActor
    var calendarVisitsOnScreen: [XCUIElement] {
        let screen = windows.firstMatch.frame
        return calendarVisits.allElementsBoundByIndex.filter {
            screen.contains(CGPoint(x: $0.frame.midX, y: screen.midY))
        }
    }

    /// The first visit of the page on screen, found again by its identifier at every look: `calendarVisits.firstMatch`
    /// can be a visit of a neighbouring page drawn off screen, and an element bound by index can move to another page.
    @MainActor
    var firstCalendarVisitOnScreen: XCUIElement {
        guard let identifier = calendarVisitsOnScreen.first?.identifier else { return calendarVisits.firstMatch }
        return descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// The times of the day view that book at a tap: the hour rows (`calendar.slot.<hour>`) and the dashed free blocks
    /// laid over the free ones (`calendar.free.<index>`, D118).
    @MainActor
    var calendarSlots: XCUIElementQuery {
        descendants(matching: .any).matching(NSPredicate(
            format: "identifier BEGINSWITH 'calendar.slot.' OR identifier BEGINSWITH 'calendar.free.'"
        ))
    }

    /// The hour of a `calendar.slot.<hour>` element.
    @MainActor
    static func slotHour(_ slot: XCUIElement) -> Int? {
        Int(slot.identifier.replacingOccurrences(of: "calendar.slot.", with: ""))
    }

    /// The hour now in the time zone `-uiCalendar` seeds (the calendar shows the day there).
    static var currentHour: Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        return calendar.component(.hour, from: Date())
    }

    /// The first free hour that can be tapped now, scrolling the day when none shows. An hour already past is
    /// preferred (booking it only warns), so the flow covers the case a professional logs a visit after the fact.
    ///
    /// Only a slot whose whole row lies between the pinned header and the floating tab bar counts: a row under the
    /// header reports `isHittable`, but the tap lands on the header's week strip and selects another day (that was the
    /// "past hour jumps to Monday" failure of 2026-10-10, docs/agent-notes/s12-release.md); a row under the tab bar
    /// lands on the bar (found after 18:30, when the day opens on the last hours).
    @MainActor
    func firstTappableSlot(file: StaticString = #filePath, line: UInt = #line) -> XCUIElement? {
        for attempt in 0..<4 {
            XCTAssertTrue(calendarSlots.firstMatch.waitToExist(timeout: 5), "no free hour", file: file, line: line)
            let window = self.windows.firstMatch.frame
            let band = calendarHeaderBottom...(window.minY + window.height * 0.75)
            let candidates = calendarSlots.allElementsBoundByIndex.filter {
                $0.exists && $0.isHittable && band.contains($0.frame.minY) && band.contains($0.frame.maxY)
            }
            if let slot = candidates.first(where: { Self.slotHour($0).map { $0 < Self.currentHour } ?? false })
                ?? candidates.first {
                return slot
            }
            if attempt.isMultiple(of: 2) { swipeDown() } else { swipeUp() }
        }
        return nil
    }

    /// The bottom of the pinned calendar header: the line under the week strip in the day mode, else the Day/Week
    /// control. Only the strip's days on screen count: the strip pages by week, so the weeks beside it are in the tree.
    @MainActor
    private var calendarHeaderBottom: CGFloat {
        let screen = windows.firstMatch.frame
        let strip = descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'calendar.stripDay.'")).allElementsBoundByIndex
            .filter { screen.contains($0.frame) }
        let summary = element("calendar.summary")
        let bottoms = strip.map(\.frame.maxY) + [element("calendar.modePicker").frame.maxY]
            + (summary.exists ? [summary.frame.maxY] : [])
        return bottoms.max() ?? 0
    }

    /// Swipes the day (or the week) to the next or the previous one, as her finger does: a horizontal drag across the
    /// content under the header, in the reading direction (`rightToLeft` for Arabic).
    @MainActor
    func swipeCalendar(forward: Bool, rightToLeft: Bool = false) {
        dragAcross(atHeight: windows.firstMatch.frame.minY + windows.firstMatch.frame.height * 0.7, forward: forward,
                   rightToLeft: rightToLeft)
    }

    /// Swipes the week strip to the next or the previous week.
    @MainActor
    func swipeStrip(forward: Bool, rightToLeft: Bool = false) {
        let screen = windows.firstMatch.frame
        let day = descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'calendar.stripDay.'")).allElementsBoundByIndex
            .first { screen.contains($0.frame) }
        XCTAssertNotNil(day, "no week strip on screen")
        dragAcross(atHeight: day?.frame.midY ?? screen.midY, forward: forward, rightToLeft: rightToLeft)
    }

    @MainActor
    private func dragAcross(atHeight height: CGFloat, forward: Bool, rightToLeft: Bool) {
        let width = windows.firstMatch.frame.width
        let towardsStart = forward != rightToLeft
        let origin = coordinate(withNormalizedOffset: .zero)
        let from = origin.withOffset(CGVector(dx: width * (towardsStart ? 0.88 : 0.12), dy: height))
        let to = origin.withOffset(CGVector(dx: width * (towardsStart ? 0.12 : 0.88), dy: height))
        from.press(forDuration: 0.05, thenDragTo: to, withVelocity: .fast, thenHoldForDuration: 0)
    }

    /// Waits until the week strip shows `day` (a start of day in São Paulo, the seeds' zone) as the selected one.
    @MainActor
    func waitForSelectedStripDay(_ day: Date, timeout: TimeInterval = 5) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .current
        let number = calendar.component(.day, from: day)
        let screen = windows.firstMatch.frame
        return XCUIElement.poll(timeout: timeout) {
            self.descendants(matching: .any)
                .matching(NSPredicate(format: "identifier == %@ AND selected == true", "calendar.stripDay.\(number)"))
                .allElementsBoundByIndex.contains { screen.contains($0.frame) }
        }
    }

    /// Opens the menu of a visit with a long press and chooses an item (`chooseContextMenuItem`), after bringing the
    /// visit clear of the pinned header.
    @MainActor
    func chooseVisitMenuItem(
        _ identifier: String, englishLabel: String, on visit: XCUIElement, file: StaticString = #filePath,
        line: UInt = #line
    ) {
        chooseContextMenuItem(
            identifier, englishLabel: englishLabel, on: visit, before: { self.bringClearOfCalendarHeader(visit) },
            file: file, line: line
        )
    }

    /// Scrolls the day until the whole visit lies between the pinned header and the lower quarter of the screen. The
    /// day view opens one hour before now, so late in the day a morning visit sits under the header, where it still
    /// reports `isHittable` but a long press lands on the week strip (found at 18:50 São Paulo, 2026-10-11). Sixteen
    /// drags at most: at the largest text Saturday's visit sits at the end of the week list, eight drags down, and
    /// the month's own line (D118) took a ninth, so the press landed short of the menu and opened the visit.
    @MainActor
    func bringClearOfCalendarHeader(_ element: XCUIElement, attempts: Int = 16) {
        let window = windows.firstMatch.frame
        let lowest = window.minY + window.height * 0.75
        for _ in 0..<attempts {
            let top = calendarHeaderBottom + 8
            let frame = element.frame
            if frame.minY >= top && frame.maxY <= lowest { return }
            let showEarlier = frame.minY < top
            let from = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: showEarlier ? 0.45 : 0.65))
            let to = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: showEarlier ? 0.65 : 0.45))
            from.press(forDuration: 0.05, thenDragTo: to)
            if element.frame == frame { return }
        }
    }

    /// Drags the content up by about a third of the screen, slowly and holding at the end, so a list does not fling
    /// past what the drag brought into view: the week at accessibility sizes is a lazy stack, which drops a visit
    /// that leaves the screen from the tree, so a `swipeUp()` could find the visit and lose it a moment later.
    @MainActor
    func dragContentUp() {
        let from = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        let to = coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35))
        from.press(forDuration: 0.05, thenDragTo: to, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    /// The identifiers of a chip family (`reschedule.slot.`), in order, to pick one by position.
    @MainActor
    func chips(prefix: String) -> [XCUIElement] {
        descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix))
            .allElementsBoundByIndex
    }

    /// The free times Edit appointment offers other than the visit's own, which it opens on, chosen (D338). Its form is
    /// a lazy list: the times exist once Date and time is on screen.
    func otherTimeChips(timeout: TimeInterval = 8) -> [XCUIElement] {
        let first = descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", "reschedule.slot.")).firstMatch
        if !first.waitToExist(timeout: timeout) { _ = scrollUntilExists(first) }
        var others = chips(prefix: "reschedule.slot.").filter { !$0.isSelected }
        // Her own day can hold no other free time (a day off keeps only the visit's): a later offered day has some.
        // Day chips don't all say which one is chosen, so each of the next few is tried in turn.
        for day in chips(prefix: "reschedule.day.").dropFirst().prefix(3) where others.isEmpty {
            day.tap()
            let slot = buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND selected == NO",
                                                    "reschedule.slot.")).firstMatch
            _ = slot.waitToExist(timeout: 3)
            others = chips(prefix: "reschedule.slot.").filter { !$0.isSelected }
        }
        return others
    }
}
