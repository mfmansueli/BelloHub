//
//  HomePageOffer.swift
//  BelloHub
//

import Foundation

/// Whether Home shows "Your booking page is not online yet" (HOME-01): her first-day goal is a first online booking,
/// and until her page is online nothing else on Home points to it. The card shows while no page exists on the server
/// (never published, a first publish running or failed) and goes away once the link works for clients. A page she
/// took offline herself (`stopped`) shows no card: she chose it, and More says it is offline. Pure.
enum HomePageOffer {
    /// What her page still misses, with what the card needs to name it ("your address and your hours").
    struct Missing: Hashable, Sendable {
        let items: [GoOnlineMinimums.Item]
        let mode: WorkplaceMode?
        let servicesGap: GoOnlineMinimums.ServicesGap?
    }

    /// What the card offers (D115, D261): one tap puts the page online when nothing is missing; without a link it
    /// says so and opens Booking page; a publish under way shows the button working; a failed one sends her to Booking
    /// page, which says why. The card is a notice, not the publish control, so it may name the next step.
    enum Step: Hashable, Sendable {
        case goOnline
        case working
        case needsLink
        /// Only her services' values are missing: "Set prices" opens Set prices (H2, two taps from Home to typing).
        case setPrices
        /// Other things are missing (`GoOnlineMinimums`): the card names them and "See what's missing" opens Booking
        /// page on its list with the rows lit.
        case incomplete(Missing)
        case failed
    }

    static func step(
        _ state: PublishState, slug: String?, missing: [GoOnlineMinimums.Item] = [],
        servicesGap: GoOnlineMinimums.ServicesGap? = nil, mode: WorkplaceMode? = nil
    ) -> Step {
        switch state {
        case .publishing: return .working
        case .error: return .failed
        case .notOnline, .online, .paused, .blocked, .stopped:
            if (slug ?? "").isEmpty { return .needsLink }
            if missing.isEmpty { return .goOnline }
            if missing == [.services], servicesGap == .noValue { return .setPrices }
            return .incomplete(Missing(items: missing, mode: mode, servicesGap: servicesGap))
        }
    }

    /// No card while her page is being read from the server at start (`confirming`, D204): it may be online already.
    static func shows(_ state: PublishState, confirming: Bool) -> Bool {
        if confirming { return false }
        return switch state {
        case .notOnline: true
        case .publishing(let wasOnline), .error(_, let wasOnline): !wasOnline
        case .online, .paused, .blocked, .stopped: false
        }
    }
}
