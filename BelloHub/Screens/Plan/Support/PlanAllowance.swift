//
//  PlanAllowance.swift
//  BelloHub
//

import Foundation

/// The free registrations on Plan's hero without a plan (D42, 2026-11-29): the ring with how many are left and the
/// caption beside it. "10 free client registrations to use" while none is used (a new account, once its count was
/// read), "6 of 10 free registrations left", then "You've used all 10 free registrations" with an empty ring. Once new
/// clients who booked online wait for the plan (D61, `HeldNewClients`), the empty ring says that instead: "2 new
/// clients waiting for approval · R$ 240" (owner, 2026-11-29). Pure, so which state shows what is tested without a
/// view.
struct PlanAllowance: Equatable, Sendable {
    enum Caption: Equatable, Sendable {
        case unused
        case left
        case usedUp
        /// All used, and new clients wait for the plan.
        case held(HeldNewClients)
    }

    let remaining: Int
    let limit: Int
    /// The new clients waiting for the plan; nil when none.
    let held: HeldNewClients?

    /// Nil where the hero shows no ring: the paywall (its headline already says all are used), any plan state other
    /// than "no plan" (checking, active, grace, payment issue, refunded keep their own words), unlimited
    /// registrations, and a count not read yet (`RegistrationUsage.unknown`, never mistaken for 0 used).
    init?(
        usage: RegistrationUsage?, state: SubscriptionState, mode: PlanViewModel.Mode, held: HeldNewClients? = nil
    ) {
        guard mode == .plan, case .none = state, let usage, usage.isKnown, !usage.isUnlimited else { return nil }
        remaining = usage.remainingFree
        limit = usage.limit
        self.held = held
    }

    /// How full the ring is: 1 with all of them left, 0 with none.
    var fraction: Double { limit > 0 ? Double(remaining) / Double(limit) : 0 }

    var caption: Caption {
        if remaining >= limit { return .unused }
        guard remaining == 0 else { return .left }
        return held.map(Caption.held) ?? .usedUp
    }

    /// The caption in `locale` (the held value is formatted in it).
    func captionText(locale: Locale) -> LocalizedStringResource {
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
        case .held(let held):
            if let value = held.valueText(locale: locale) {
                LocalizedStringResource(
                    "plan.registrations.held", defaultValue: "\(held.count) new clients waiting for approval · \(value)"
                )
            } else {
                LocalizedStringResource(
                    "plan.registrations.held.noValue", defaultValue: "\(held.count) new clients waiting for approval"
                )
            }
        }
    }
}
