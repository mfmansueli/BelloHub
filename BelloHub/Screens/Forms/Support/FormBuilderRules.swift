//
//  FormBuilderRules.swift
//  BelloHub
//

import Foundation

/// The builder's small rules, with no IO: the toast a save shows, when "At least one question" shows, and when "Next
/// question" is offered.
enum FormBuilderRules {
    /// "At least one question" shows only once she tried to test or save a form with none (D188, B5): a blank form
    /// opens with no warning, the keyboard already in its name.
    static func showsEmptyWarning(questionCount: Int, triedToFinish: Bool) -> Bool {
        triedToFinish && questionCount == 0
    }

    /// "Next question" (D188, B4) keeps the question she is writing and opens a new blank one, while the form still has
    /// room for both. `savedCount` is how many questions the form holds without the one in the editor; `isNew` says the
    /// one in the editor is not among them yet.
    static func offersNextQuestion(savedCount: Int, isNew: Bool) -> Bool {
        savedCount + (isNew ? 1 : 0) < CustomFormRules.maxQuestions
    }

    /// "Form created", "Saved", or "Saved as version 2. Earlier answers stay as they are."
    static func savedMessage(_ outcome: FormsService.SaveOutcome) -> String {
        switch outcome {
        case .created:
            return String(interface: LocalizedStringResource("formBuilder.saved.created"))
        case .updated, .unchanged:
            return String(interface: LocalizedStringResource("formBuilder.saved"))
        case .newVersion(let form):
            let version = form.version
            return String(interface: LocalizedStringResource(
                "formBuilder.saved.version",
                defaultValue: "Saved as version \(version). Earlier answers stay as they are."
            ))
        }
    }
}
