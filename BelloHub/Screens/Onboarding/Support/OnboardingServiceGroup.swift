//
//  OnboardingServiceGroup.swift
//  BelloHub
//

/// The rows of the Services step under one heading: her own services (no profession), or the suggestions of one,
/// in its ready-made categories.
struct OnboardingServiceGroup: Identifiable, Equatable, Sendable {
    let profession: ProfessionID?
    /// The profession's name; nil when the group needs no heading.
    let title: String?
    let categories: [OnboardingServiceCategory]

    var id: String { profession?.rawValue ?? "hers" }

    /// Every row of the group, in the order on screen.
    var rows: [OnboardingServiceRow] { categories.flatMap(\.rows) }
}
