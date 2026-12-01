//
//  FormReviewDecision.swift
//  BelloHub
//

import Foundation

/// What she decided when she reviewed an answer to one of her forms (FORMS-C, D133). The answer always stays in the
/// client's history; only `updateField` changes the record, and only after she confirms the before and after.
/// Raw values are stored: never rename.
enum FormReviewDecision: String, Codable, CaseIterable, Identifiable, Sendable {
    case historyOnly
    case updateField

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .historyOnly: LocalizedStringResource("formReview.decision.history")
        case .updateField: LocalizedStringResource("formReview.decision.update")
        }
    }
}
