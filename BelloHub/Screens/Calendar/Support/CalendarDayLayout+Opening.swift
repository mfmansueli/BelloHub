//
//  CalendarDayLayout+Opening.swift
//  BelloHub
//

import Foundation

extension CalendarDayLayout {
    /// Where the day view opens.
    enum Opening: Equatable {
        /// The top of the day: the day-off view, or the card that sends her link on a day with nothing booked.
        case top
        /// The hour mark at this index of `hourMarks`.
        case hour(Int)
    }

    /// An empty or closed day shows its next step above the hours (WORK-25): the day-off view, or the card that sends
    /// her link (D118).
    var showsNextStepAbove: Bool { visits.isEmpty || isClosed }

    /// Where the day opens. A day whose next step sits above the hours opens at its top, so the step is in view without
    /// scrolling (opened at the first hour, the pinned header hid it). A day with visits opens
    /// an hour before now when it is today, otherwise at its first visit.
    func opening(now: Date, isToday: Bool) -> Opening {
        if showsNextStepAbove { return .top }
        let target = if isToday, window.contains(now) {
            now.addingTimeInterval(-3_600)
        } else {
            visits.first?.interval.start ?? window.start
        }
        return .hour(hourMarks.lastIndex { $0 <= target } ?? 0)
    }
}
