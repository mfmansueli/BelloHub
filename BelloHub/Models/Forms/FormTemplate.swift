//
//  FormTemplate.swift
//  BelloHub
//

import Foundation

/// One ready-made form of the library "Templates for your profession" (D122): questions, answers and example values
/// that already add up, ranges with neutral names and empty texts. "Use" makes her own copy
/// (`CustomFormRules.copy`); the template itself never changes and is never stored.
struct FormTemplate: Identifiable, Hashable, Sendable {
    /// Stable across languages and app versions; stored on her copy as `templateKey`.
    let key: String
    /// The professions it is offered to. Empty means every profession.
    let professions: [ProfessionID]
    let form: CustomForm

    var id: String { key }
}
