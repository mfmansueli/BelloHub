//
//  HomeOffer.swift
//  BelloHub
//

/// The one offer Home makes at a time (D162). What she can put away with "Not now" goes first, so the page offer, which
/// stands until her page is online, hides nothing for long. Notifications come last: Alerts and the booking page keep
/// the way to turn them on. Pure.
enum HomeOffer: Equatable, Sendable {
    /// New clients who booked online wait for the plan, or the free registrations are ending (D42, D61).
    case registration(RegistrationNudge.Card)
    /// Her page is not online yet (HOME-01).
    case page(HomePageOffer.Step)
    case notifications

    /// The page offer's step when this is the page offer. It stands in the one notice slot under the greeting
    /// (`HomeNotices`), not in the day's list: on the first day nothing brings a first online booking closer, and
    /// beside a time-zone line it was a second notice on Home (IN-10).
    var pageStep: HomePageOffer.Step? {
        if case .page(let step) = self { step } else { nil }
    }

    static func current(
        registration: RegistrationNudge.Card?, page: HomePageOffer.Step?, notifications: Bool
    ) -> HomeOffer? {
        if let registration { return .registration(registration) }
        if let page { return .page(page) }
        return notifications ? .notifications : nil
    }
}
