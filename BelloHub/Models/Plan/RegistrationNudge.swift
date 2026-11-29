//
//  RegistrationNudge.swift
//  BelloHub
//

import Foundation

/// Where the free-registration counter shows while she works (FT-12, D42), and when. Clients shows a compact line from
/// the first registration ("7 of 10 free registrations used · See plans"); Home adds a card once 3 or fewer are left,
/// which she can put away for that count: a dismissal at 3 left keeps it away until 2 are left, and so on. At 0 the
/// card says the free registrations are used; put away, it comes back after `usedUpPause`, because nothing else would
/// bring it back (the count no longer moves). With a plan, or while the plan is not known yet, nothing shows: a paying
/// professional is never told about a limit she does not have. Pure; time comes in as `now`.
///
/// Once new clients who booked online wait for the plan (D61, `HeldNewClients`), that card takes the place of "free
/// registrations used" (owner, 2026-11-29: the money waiting is what moves her to subscribe). Put away, it stays away
/// until a request that was not there arrives.
enum RegistrationNudge {
    /// Home's card shows from this many free registrations left.
    static let homeThreshold = 3
    /// How long "free registrations used" stays away once she put it away.
    static let usedUpPause: TimeInterval = 30 * 24 * 60 * 60

    /// What Home's card says.
    enum Card: Equatable, Sendable {
        /// 1 to 3 free registrations left.
        case fewLeft(remaining: Int)
        /// All the free registrations are used.
        case usedUp
        /// All used, and new clients who booked online wait for the plan.
        case held(HeldNewClients)

        var remaining: Int {
            switch self {
            case .fewLeft(let remaining): remaining
            case .usedUp, .held: 0
            }
        }
    }

    /// She put the card away when `remaining` free registrations were left.
    struct Dismissal: Codable, Hashable, Sendable {
        let remaining: Int
        let at: Date
        /// The held requests the card counted when she put it away (`Card.held`); nil for the other cards. Server
        /// booking ids only, never a name or a phone.
        let requestIDs: [String]?

        init(remaining: Int, at: Date, requestIDs: [String]? = nil) {
            self.remaining = remaining
            self.at = at
            self.requestIDs = requestIDs
        }
    }

    /// The Clients tab's line: from the first registration, until there is a plan.
    static func showsClientsLine(_ usage: RegistrationUsage, planKnown: Bool) -> Bool {
        planKnown && !usage.isUnlimited && usage.used >= 1
    }

    /// Home's card, or nil. `held` (`HeldNewClients.make`) wins over the count while it is not put away; put away, no
    /// other card shows in its place.
    static func homeCard(
        _ usage: RegistrationUsage, planKnown: Bool, held: HeldNewClients? = nil, dismissals: [Dismissal], now: Date
    ) -> Card? {
        if let held {
            let seen = Set(dismissals.flatMap { $0.requestIDs ?? [] })
            return Set(held.requestIDs).isSubset(of: seen) ? nil : .held(held)
        }
        guard planKnown, !usage.isUnlimited, usage.remainingFree <= homeThreshold else { return nil }
        let card: Card = usage.isFreeAllowanceUsed ? .usedUp : .fewLeft(remaining: usage.remainingFree)
        let hidden = dismissals.contains { dismissal in
            guard dismissal.remaining == card.remaining else { return false }
            return card != .usedUp || now.timeIntervalSince(dismissal.at) < usedUpPause
        }
        return hidden ? nil : card
    }

    /// The dismissals after she puts `card` away: one per count, the latest kept. The held card's counts as "all used"
    /// too, so the plain card does not step in when the requests are answered.
    static func dismissing(_ card: Card, in dismissals: [Dismissal], now: Date) -> [Dismissal] {
        let requestIDs: [String]? = if case .held(let held) = card { held.requestIDs } else { nil }
        return dismissals.filter { $0.remaining != card.remaining }
            + [Dismissal(remaining: card.remaining, at: now, requestIDs: requestIDs)]
    }
}
