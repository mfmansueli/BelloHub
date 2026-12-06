//
//  ScriptedFormDraftModel.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// `-uiFormModel scripted`: an "Apple Intelligence" that is available and turns every line ending in "?" into a
/// question, the skin-type line into one choice, so a UI test can walk the AI path on a simulator. DEBUG only.
struct ScriptedFormDraftModel: FormDraftModel {
    func availability(for locale: Locale) -> FormDraftModelAvailability { .available }

    func questions(from lines: [String], locale: Locale) async throws -> [CustomFormQuestion] {
        FormImportRules.draft(from: lines).questions.map { item in
            var question = item.question
            // What the model adds over the rule: a text answer that lists choices becomes several choices.
            if question.kind == .singleChoice { question.kind = .multipleChoice }
            return question
        }
    }
}
#endif
