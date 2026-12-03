//
//  PlanIntro.swift
//  BelloHub
//

import Foundation

/// Why the plan opened, in place of the paywall's own headline (12A): what she was doing, and that what she has stays.
struct PlanIntro {
    let title: LocalizedStringResource
    let message: LocalizedStringResource
    /// What she came for, first of the included lines (12A): "Your own forms, with points and templates".
    let feature: String
    /// "Not now" under the purchase button; the sheet's close does the same.
    let notNow: LocalizedStringResource
    let notNowIdentifier: String
}
