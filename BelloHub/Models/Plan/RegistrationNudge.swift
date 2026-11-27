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

        var remaining: Int {
            switch self {
            case .fewLeft(let remaining): remaining
            case .usedUp: 0
            }
        }
    }

    /// She put the card away when `remaining` free registrations were left.
    struct Dismissal: Codable, Hashable, Sendable {
        let remaining: Int
        let at: Date
    }

    /// The Clients tab's line: from the first registration, until there is a plan.
    static func showsClientsLine(_ usage: RegistrationUsage, planKnown: Bool) -> Bool {
        planKnown && !usage.isUnlimited && usage.used >= 1
    }

    /// Home's card, or nil.
    static func homeCard(
        _ usage: RegistrationUsage, planKnown: Bool, dismissals: [Dismissal], now: Date
    ) -> Card? {
        guard planKnown, !usage.isUnlimited, usage.remainingFree <= homeThreshold else { return nil }
        let card: Card = usage.isFreeAllowanceUsed ? .usedUp : .fewLeft(remaining: usage.remainingFree)
        let hidden = dismissals.contains { dismissal in
            guard dismissal.remaining == card.remaining else { return false }
            return card != .usedUp || now.timeIntervalSince(dismissal.at) < usedUpPause
        }
        return hidden ? nil : card
    }

    /// The dismissals after she puts `card` away: one per count, the latest kept.
    static func dismissing(_ card: Card, in dismissals: [Dismissal], now: Date) -> [Dismissal] {
        dismissals.filter { $0.remaining != card.remaining } + [Dismissal(remaining: card.remaining, at: now)]
    }
}
