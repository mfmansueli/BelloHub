//
//  ScriptedFormDraftModel.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// `-uiFormModel scripted`: an "Apple Intelligence" that is available and decides every flagged item the same way
/// (one answer; a line is a question), so a UI test can walk the model's path on a simulator. DEBUG only.
struct ScriptedFormDraftModel: FormDraftModel {
    func availability(for locale: Locale) -> FormDraftModelAvailability { .available }

    func decide(_ checks: [FormDraftCheck], locale: Locale) async throws -> [FormDraftVerdict] {
        try? await Task.sleep(for: .milliseconds(300))
        return checks.map { check in
            FormDraftVerdict(index: check.index, choice: check.question == .oneOrSeveral ? .one : .question)
        }
    }
}
#endif
