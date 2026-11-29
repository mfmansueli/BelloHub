//
//  CalendarPaging.swift
//  BelloHub
//

import Foundation

/// How the Calendar moves between days and weeks (docs/09-MOTION.md section 8.5). The day (or, in the week mode, the
/// week) is a page of the native paging scroll view: it follows her finger, its neighbours are drawn as they come in,
/// and right-to-left languages flip the order by themselves. A day chosen any other way (the week strip, Today, the
/// month calendar, a day another tab opens, VoiceOver's previous and next) is a jump, which crossfades in place, so
/// nothing travels across days she did not ask to see. Pure, so the pages, the steps and the week strip's motion are
/// tested without a view.
enum CalendarPaging {
    /// How the content (or the week strip) gets from what it shows to what it must show.
    enum Change: Equatable, Sendable {
        /// The same page: nothing moves.
        case none
        /// The page right next to it, later (`forward`) or earlier: it scrolls there, as a swipe would.
        case page(forward: Bool)
        /// Anywhere else: it crossfades (the content) or is simply there (the week strip).
        case jump
    }

    /// Pages each side of the anchor: a year of days, and a year of weeks. A day chosen further away moves the anchor
    /// (`needsNewAnchor`), which builds the pages again around it during the jump's crossfade.
    static let dayRadius = 366
    static let weekRadius = 53

    /// The days of one page: 1 in the day mode, 7 in the week mode.
    static func pageLength(_ mode: CalendarViewModel.Mode) -> Int {
        mode == .day ? 1 : 7
    }

    /// The page that shows `day`: the start of that day, or the start of its week.
    static func page(of day: Date, mode: CalendarViewModel.Mode, days: CalendarDays) -> Date {
        mode == .day ? days.start(of: day) : days.week(containing: day).first ?? days.start(of: day)
    }

    /// Every page the pager holds around `anchor`, in time order (the pager lays them out in the reading direction).
    static func pages(around anchor: Date, mode: CalendarViewModel.Mode, days: CalendarDays) -> [Date] {
        let first = page(of: anchor, mode: mode, days: days)
        let radius = mode == .day ? dayRadius : weekRadius
        let length = pageLength(mode)
        return (-radius...radius).map { days.adding(days: $0 * length, to: first) }
    }

    /// The week strip's pages: the first day of each week around `anchor`.
    static func weeks(around anchor: Date, days: CalendarDays) -> [Date] {
        pages(around: anchor, mode: .week, days: days)
    }

    /// Whether `day` lies outside the pages built around `anchor` (or on their last page, where there is no
    /// neighbour to swipe to).
    static func needsNewAnchor(for day: Date, anchor: Date, mode: CalendarViewModel.Mode, days: CalendarDays) -> Bool {
        let pages = pages(around: anchor, mode: mode, days: days)
        guard let first = pages.first, let last = pages.last else { return true }
        let target = page(of: day, mode: mode, days: days)
        return target <= first || target >= last
    }

    /// From the page showing `old` to the one showing `new`: the next or previous page, the same one, or a jump.
    static func change(from old: Date, to new: Date, mode: CalendarViewModel.Mode, days: CalendarDays) -> Change {
        let from = page(of: old, mode: mode, days: days)
        let target = page(of: new, mode: mode, days: days)
        if from == target { return .none }
        let length = pageLength(mode)
        if days.adding(days: length, to: from) == target { return .page(forward: true) }
        if days.adding(days: -length, to: from) == target { return .page(forward: false) }
        return .jump
    }

    /// The same weekday `weeks` weeks away: a swipe on the week strip keeps the weekday she was looking at, as the
    /// iPhone's Calendar does.
    static func sameWeekday(as day: Date, weeksAway weeks: Int, days: CalendarDays) -> Date {
        days.adding(days: 7 * weeks, to: day)
    }

    /// The day `steps` pages away in `mode` (VoiceOver's previous and next day or week).
    static func step(_ day: Date, by steps: Int, mode: CalendarViewModel.Mode, days: CalendarDays) -> Date {
        days.adding(days: steps * pageLength(mode), to: day)
    }
}
