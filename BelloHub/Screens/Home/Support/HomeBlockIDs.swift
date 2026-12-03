//
//  HomeBlockIDs.swift
//  BelloHub
//

import Foundation

/// The identities of what Home shows, in order (D162): the page offer, the visit on the card (or the clear day), each
/// visit of the rest of today, each line to sort out, and the other offers.
/// `motionRows` watches them so only a block or a row that really came or went moves (docs/09-MOTION.md section
/// 3.10). Pure.
enum HomeBlockIDs {
    /// How many visits of the rest of today Home lists before "See all", which opens the day in Calendar.
    static let restShown = 3

    /// The rows a capped list shows: the first `limit`.
    static func shown<Item>(_ items: [Item], limit: Int) -> [Item] {
        Array(items.prefix(limit))
    }

    /// Whether a capped list ends with "See all": only when some rows are left out.
    static func showsSeeAll(count: Int, limit: Int) -> Bool {
        count > limit
    }

    /// The registration offer's block: a count, or "held" once new clients wait for the plan.
    static func registrationID(_ card: RegistrationNudge.Card) -> String {
        if case .held = card { return "registration.held" }
        return "registration.\(card.remaining)"
    }

    static func offerID(_ offer: HomeOffer) -> String {
        switch offer {
        case .registration(let card): registrationID(card)
        // Every step of the page is the same block: it changes in place.
        case .page: "pageOffline"
        case .notifications: "notifications"
        }
    }

    static func make(digest: AgendaDigest, toSort: HomeToSort, offer: HomeOffer? = nil) -> [String] {
        var ids: [String] = []
        if let offer, offer.isBeforeCard { ids.append(offerID(offer)) }
        if digest.isDayClear { ids.append("empty") }
        if let next = digest.nextVisit { ids.append("next.\(next.id.uuidString)") }
        ids += shown(digest.restOfToday, limit: restShown).map { "rest.\($0.id.uuidString)" }
        if showsSeeAll(count: digest.restOfToday.count, limit: restShown) { ids.append("rest.seeAll") }
        ids += toSort.first.map { "toSort.\($0.id)" }
        if let offer, !offer.isBeforeCard { ids.append(offerID(offer)) }
        return ids
    }
}
