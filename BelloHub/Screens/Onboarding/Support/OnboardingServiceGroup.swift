//
//  OnboardingServiceGroup.swift
//  BelloHub
//

/// The rows of the Services step under one heading: her own services (no profession), or the suggestions of one.
struct OnboardingServiceGroup: Identifiable, Equatable, Sendable {
    let profession: ProfessionID?
    /// The profession's name; nil when the group needs no heading.
    let title: String?
    let rows: [OnboardingServiceRow]

    var id: String { profession?.rawValue ?? "hers" }
}
