//
//  HomeNotice.swift
//  BelloHub
//

/// A notice that can stand under Home's greeting (D125). The product cards of the day (page offer, free registrations,
/// held clients) are not here: they sit in the day's list with their own actions.
enum HomeNotice: Hashable, Identifiable, Sendable {
    /// The iPhone is in another time zone than her business (tz-mismatch-notice).
    case timeZone
    /// Her working hours could not be read: the day may show the wrong open times.
    case hoursFailed
    case sync(SyncNotice)

    var id: Self { self }
}
