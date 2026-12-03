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

    func customFormDrafts() -> [CustomFormDraft] {
        customFormDraftsByID.values.sorted { $0.id.uuidString < $1.id.uuidString }
    }

    func save(_ draft: CustomFormDraft) {
        customFormDraftsByID[draft.id] = draft
        changes.notify()
    }

    func deleteCustomFormDraft(formID: UUID) {
        guard customFormDraftsByID.removeValue(forKey: formID) != nil else { return }
        changes.notify()
    }

    func deleteCustomForm(formID: UUID) throws {
        let versions = customForms().filter { $0.formID == formID }
        guard !versions.isEmpty else { return }
        guard CustomFormRules.canDelete(
            versions: versions, links: formLinks().count { $0.target.formID == formID },
            answers: formResponses(toForm: formID).count
        ) else { throw FormTemplateError.inUse }
        for version in versions { customFormsByID[version.id] = nil }
        customFormDraftsByID[formID] = nil
        changes.notify()
    }
}
#endif
