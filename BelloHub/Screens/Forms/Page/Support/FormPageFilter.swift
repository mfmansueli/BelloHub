//
//  FormPageFilter.swift
//  BelloHub
//

import Foundation

/// What the line of a form's page shows (D163, F3).
enum FormPageFilter: String, CaseIterable, Identifiable, Sendable {
    /// Every answer, and the links still without one.
    case all
    /// The answers she has not seen.
    case toSee
    /// Every link, also those that ended.
    case links

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .all: "formAnswers.all"
        case .toSee: "formAnswers.toSee"
        case .links: "forms.page.links"
        }
    }
}
