//
//  FormDraftModel.swift
//  BelloHub
//

import Foundation

/// Builds the questions of her form from the lines read off it, with Apple Intelligence on the iPhone (D189): it
/// guesses each question's kind (yes or no, one choice, several choices, text, number) and its choices. It only
/// copies her form; it never concludes or adds anything (D9), and `FormImportRules.keepsToSource` drops whatever is
/// not on the paper. Nothing leaves the iPhone. A test passes a fake; `-uiNoAI` forces the rule path.
@MainActor
protocol FormDraftModel {
    /// Whether the model can be used now, for a form written in `locale`'s language.
    func availability(for locale: Locale) -> FormDraftModelAvailability

    /// The questions of the form, in its order. Throws when the model fails; the caller then uses the rule.
    func questions(from lines: [String], locale: Locale) async throws -> [CustomFormQuestion]
}
