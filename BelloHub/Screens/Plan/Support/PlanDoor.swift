//
//  PlanDoor.swift
//  BelloHub
//

import Foundation

/// Where the Plan screen was opened from (D178). The screen is the same from every door: only the line under
/// "Bello Hub PRO" (`PlanStatusLine`) and the benefit that comes first (`PlanBenefit.ordered`) change.
enum PlanDoor: Equatable, Sendable {
    /// More › Your plan, or "See plans" on Clients and Home: her free registrations left.
    case plan
    /// A new client after the 10 free registrations (D42): by hand, from an import, or an online booking to approve.
    case registrationLimit
    /// Her own forms need Pro (D121).
    case forms

    /// The page's layout: the plan from More, or the sheet another screen opens.
    var mode: PlanViewModel.Mode {
        self == .plan ? .plan : .paywall
    }
}
