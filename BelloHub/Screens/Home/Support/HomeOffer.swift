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

    /// The page offer stands before the card: on the first day nothing brings a first online booking closer.
    var isBeforeCard: Bool {
        if case .page = self { true } else { false }
    }

    static func current(
        registration: RegistrationNudge.Card?, page: HomePageOffer.Step?, notifications: Bool
    ) -> HomeOffer? {
        if let registration { return .registration(registration) }
        if let page { return .page(page) }
        return notifications ? .notifications : nil
    }
}
