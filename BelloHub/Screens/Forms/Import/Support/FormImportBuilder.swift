//
//  FormImportBuilder.swift
//  BelloHub
//

import Foundation

/// Turns what was read into the questions she reviews (D189): with Apple Intelligence when the model is available for
/// the form's language, and with the plain rule otherwise or when the model fails. The model's questions are held to
/// the paper (`FormImportRules.keepsToSource`) and placed on the line they came from. Not a View or a ViewModel, so
/// every availability branch is tested with a fake model.
@MainActor
struct FormImportBuilder {
    /// How the questions were built, for the review's line.
    enum Method: Equatable, Sendable {
        case intelligence
        case rule
    }

    let model: any FormDraftModel

    func draft(from lines: [String], locale: Locale) async -> (FormImportDraft, Method) {
        let ruled = FormImportRules.draft(from: lines)
        guard model.availability(for: locale).usesModel,
              let built = try? await model.questions(from: lines, locale: locale) else { return (ruled, .rule) }
        let kept = FormImportRules.keepsToSource(built, lines: lines)
        guard !kept.isEmpty else { return (ruled, .rule) }
        let located = FormImportRules.located(kept, in: lines)
            .filter { !FormImportRules.isPersonalDetail($0.source) }
        return (FormImportDraft(title: ruled.title, questions: located, leftOut: ruled.leftOut), .intelligence)
    }
}
