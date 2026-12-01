//
//  HomeBlockIDs.swift
//  BelloHub
//

import Foundation

/// The identities of what Home shows, in order: the card that puts her page online, the visit on the hero card, each
/// line of "Today", the records to follow up, each visit of the rest of today and the people to reach out to.
/// `motionRows` watches them so only a block or a row that really came or went moves (docs/09-MOTION.md section
/// 3.10). Pure.
enum HomeBlockIDs {
    /// How many records to follow up Home lists before "See all".
    static let recordsShown = 3
    /// How many visits to close Home lists before "See all".
    static let toCloseShown = 3
    /// How many of today's pending lines Home lists before "See all" (D108: a card never grows without end).
    static let pendingShown = 3
    /// How many visits of the rest of today Home lists before "See all", which opens the day in Calendar.
    static let restShown = 3

    /// The rows a capped card shows: the first `limit`.
    static func shown<Item>(_ items: [Item], limit: Int) -> [Item] {
        Array(items.prefix(limit))
    }

    /// Whether a capped card ends with "See all (N)": only when some rows are left out.
    static func showsSeeAll(count: Int, limit: Int) -> Bool {
        count > limit
    }

    /// The registration card's block: a count, or "held" once new clients wait for the plan.
    static func registrationID(_ card: RegistrationNudge.Card) -> String {
        if case .held = card { return "registration.held" }
        return "registration.\(card.remaining)"
    }

    static func make(
        digest: AgendaDigest, pending: HomePending, records: RecordPending = .empty, reachOut: HomeReachOut,
        toClose: [Appointment] = [], showsPageOffer: Bool = false, registrationCard: RegistrationNudge.Card? = nil
    ) -> [String] {
        var ids: [String] = []
        if showsPageOffer { ids.append("pageOffline") }
        if digest.isDayClear { ids.append("empty") }
        if let next = digest.nextVisit { ids.append("next.\(next.id.uuidString)") }
        ids += shown(pending.items, limit: pendingShown).map { "today.\($0.id)" }
        if showsSeeAll(count: pending.items.count, limit: pendingShown) { ids.append("today.seeAll") }
        ids += toClose.prefix(HomeBlockIDs.toCloseShown).map { "toClose.\($0.id.uuidString)" }
        ids += records.items.prefix(HomeBlockIDs.recordsShown).map { "records.\($0.id)" }
        ids += shown(digest.restOfToday, limit: restShown).map { "rest.\($0.id.uuidString)" }
        if showsSeeAll(count: digest.restOfToday.count, limit: restShown) { ids.append("rest.seeAll") }
        if let registrationCard { ids.append(registrationID(registrationCard)) }
        ids += reachOut.preview.map { "reachOut.\($0.client.id.uuidString)" }
        return ids
    }
}
