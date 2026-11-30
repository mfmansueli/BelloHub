//
//  InMemoryClientRecordRepository+CustomForms.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension InMemoryClientRecordRepository {
    func customForms() -> [CustomForm] {
        customFormsByID.values
            .sorted { ($0.formID.uuidString, $0.version) < ($1.formID.uuidString, $1.version) }
    }

    func save(_ form: CustomForm) throws {
        guard let merged = CustomFormRules.merged(form, over: customFormsByID[form.id]) else {
            throw FormTemplateError.versionLocked
        }
        customFormsByID[form.id] = merged
        changes.notify()
    }
}
#endif
