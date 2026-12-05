//
//  HomeNotice.swift
//  BelloHub
//

/// A notice that can stand under Home's greeting (D125). The page offer is one of them (IN-10: one notice on Home);
/// the other product cards (free registrations, held clients, notifications) sit in the day's list with their own
/// actions.
enum HomeNotice: Hashable, Identifiable, Sendable {
    /// The iPhone is in another time zone than her business (tz-mismatch-notice).
    case timeZone
    /// Her working hours could not be read: the day may show the wrong open times.
    case hoursFailed
    /// Her booking page is not online yet (HOME-01): the card with its one tap.
    case page(HomePageOffer.Step)
    case sync(SyncNotice)

    var id: Self { self }
}
