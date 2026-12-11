//
//  ServicesReadiness.swift
//  BelloHub
//

import Foundation

/// What the "Services" row of the readiness list says (canvas `servicos-editor-2026-12` B2, B4, O4; D256, D261).
/// Pure. `GoOnlineMinimums` stays the one owner of the rule (what can be booked, and why nothing can); this only
/// counts and picks the words, so the row gives the real reason instead of "4 services · Required" (the row used to
/// count switched-on services while the rule counted bookable ones).
struct ServicesReadiness: Equatable, Sendable {
    /// What the row reads as.
    enum Wording: Equatable, Sendable {
        /// Every switched-on service can be booked: "2 services".
        case count(Int)
        /// At least one can be booked and others still wait for a value: "5 services · 1 with a price", then a neutral
        /// "Set the other 4 whenever you like". Done: one bookable service is the minimum (D215).
        case review(total: Int, withValue: Int, waiting: Int)
        /// Nothing can be booked for lack of values: "Set your services' prices" with the amber "No price" chip, or
        /// on the setup's Ready step the neutral next step (O4).
        case setPrices(total: Int)
        /// No service at all.
        case noServices
        /// Every service is switched off.
        case allOff
        /// The switched-on services have no length (not reachable from the editor).
        case noTime
    }

    /// Switched-on services.
    let active: Int
    /// Switched-on services still waiting for a value (`ServiceValue.waiting`).
    let waiting: Int
    /// Why nothing can be booked; nil when something can.
    let gap: GoOnlineMinimums.ServicesGap?

    init(services: [Service]) {
        active = services.filter(\.isActive).count
        waiting = ServiceValue.waiting(services).count
        gap = GoOnlineMinimums.servicesGap(services)
    }

    init(active: Int, waiting: Int, gap: GoOnlineMinimums.ServicesGap?) {
        self.active = active
        self.waiting = waiting
        self.gap = gap
    }

    /// At least one service can be booked: the minimum is met.
    var isMet: Bool { gap == nil }

    /// Values are what is missing, so Set prices is the screen that fixes the row.
    var waitsForValues: Bool { waiting > 0 }

    var wording: Wording {
        switch gap {
        case .noServices: .noServices
        case .allOff: .allOff
        case .noValue: .setPrices(total: active)
        case .noTime: .noTime
        case nil where waiting > 0: .review(total: active, withValue: active - waiting, waiting: waiting)
        case nil: .count(active)
        }
    }
}
