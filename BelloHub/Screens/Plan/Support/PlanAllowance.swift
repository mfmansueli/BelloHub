//
//  PlanAllowance.swift
//  BelloHub
//

import Foundation

/// The free registrations on Plan's hero without a plan (D42, 2026-11-29): the ring with how many are left and the
/// caption beside it. "10 free client registrations to use" while none is used (a new account, once its count was
/// read), "6 of 10 free registrations left", then "You've used all 10 free registrations" with an empty ring. Pure, so
/// which state shows what is tested without a view.
struct PlanAllowance: Equatable, Sendable {
    enum Caption: Equatable, Sendable {
        case unused
        case left
        case usedUp
    }

    let remaining: Int
    let limit: Int

    /// Nil where the hero shows no ring: the paywall (its headline already says all are used), any plan state other
    /// than "no plan" (checking, active, grace, payment issue, refunded keep their own words), unlimited
    /// registrations, and a count not read yet (`RegistrationUsage.unknown`, never mistaken for 0 used).
    init?(usage: RegistrationUsage?, state: SubscriptionState, mode: PlanViewModel.Mode) {
        guard mode == .plan, case .none = state, let usage, usage.isKnown, !usage.isUnlimited else { return nil }
        remaining = usage.remainingFree
        limit = usage.limit
    }

    /// How full the ring is: 1 with all of them left, 0 with none.
    var fraction: Double { limit > 0 ? Double(remaining) / Double(limit) : 0 }

    var caption: Caption {
        if remaining >= limit { return .unused }
        return remaining == 0 ? .usedUp : .left
    }

    var captionText: LocalizedStringResource {
        switch caption {
        case .unused:
            LocalizedStringResource(
                "plan.registrations.unused", defaultValue: "\(limit) free client registrations to use"
            )
        case .left:
            LocalizedStringResource(
                "plan.registrations.left", defaultValue: "\(remaining) of \(limit) free registrations left"
            )
        case .usedUp:
            LocalizedStringResource(
                "plan.registrations.usedUp", defaultValue: "You've used all \(limit) free registrations"
            )
        }
    }
}
