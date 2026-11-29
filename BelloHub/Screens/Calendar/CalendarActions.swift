//
//  CalendarActions.swift
//  BelloHub
//

import Foundation

/// What the pages of the Calendar tab can ask the screen to do. The screen owns the sheets and the navigation; a page
/// only says what she tapped.
struct CalendarActions {
    /// New appointment, at a time or with none chosen.
    let book: (Date?) -> Void
    let reschedule: (UUID) -> Void
    let cancel: (UUID) -> Void
    let editBlock: (UUID) -> Void
    /// A day of the week grid or list opens in the day view.
    let openDay: (Date) -> Void
    /// More › Booking page (the free day's card while her page is not online).
    let openBookingPage: () -> Void
    /// More › Availability (a day off).
    let openHours: () -> Void
    /// The day view, from the week (its link under the grid).
    let showDayView: () -> Void
}
