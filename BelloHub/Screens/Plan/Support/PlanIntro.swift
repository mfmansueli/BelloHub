//
//  PlanIntro.swift
//  BelloHub
//

import Foundation

/// Why the plan opened, in place of the paywall's own headline (12A): what she was doing, and that what she has stays.
struct PlanIntro {
    let title: LocalizedStringResource
    let message: LocalizedStringResource
    /// "Not now" under the purchase button; the sheet's close does the same.
    let notNow: LocalizedStringResource
    let notNowIdentifier: String
}
