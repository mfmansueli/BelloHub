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
    static func shows(_ state: PublishState) -> Bool {
        switch state {
        case .notOnline: true
        case .publishing(let wasOnline), .error(_, let wasOnline): !wasOnline
        case .online, .paused, .blocked, .stopped: false
        }
    }
}
