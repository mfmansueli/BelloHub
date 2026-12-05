//
//  OnboardingServiceCategory.swift
//  BelloHub
//

/// The rows of one ready-made category under a profession on the Services step ("Body" under Esthetician).
struct OnboardingServiceCategory: Identifiable, Equatable, Sendable {
    /// The category's key, the same in every language; empty for her own services.
    let key: String
    /// The category's name; nil when the profession's rows need no heading (one category).
    let title: String?
    let rows: [OnboardingServiceRow]

    var id: String { key }
}
