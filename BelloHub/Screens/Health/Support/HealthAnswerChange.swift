//
//  HealthAnswerChange.swift
//  BelloHub
//

import Foundation

/// One answer of the health form that is not what it was the last time (CV-RE1): "Medication: None → Isotretinoin".
struct HealthAnswerChange: Identifiable, Hashable, Sendable {
    let key: String
    let name: String
    /// What the earlier form said; nil when that form did not ask it.
    let before: String?
    let after: String

    var id: String { key }
}
