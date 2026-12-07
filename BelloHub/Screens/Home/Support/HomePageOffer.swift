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
    /// What the card offers (D115): one tap puts the page online when her link is saved; without a link it says so and
    /// opens Booking page; a publish under way shows the button working; a failed one sends her to Booking page, which
    /// says why.
    enum Step: Equatable {
        case goOnline
        case working
        case needsLink
        /// Something else her page needs first (`GoOnlineMinimums`, D215): the card opens Booking page, whose list
        /// says what.
        case incomplete
        case failed
    }

    static func step(_ state: PublishState, slug: String?, missing: [GoOnlineMinimums.Item] = []) -> Step {
        switch state {
        case .publishing: .working
        case .error: .failed
        case .notOnline, .online, .paused, .blocked, .stopped:
            (slug ?? "").isEmpty ? .needsLink : missing.isEmpty ? .goOnline : .incomplete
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
