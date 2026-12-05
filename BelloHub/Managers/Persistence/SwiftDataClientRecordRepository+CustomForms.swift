//
//  SwiftDataClientRecordRepository+CustomForms.swift
//  BelloHub
//

import Foundation

extension SwiftDataClientRecordRepository {
    func customForms() throws -> [CustomForm] {
        try values(CustomForm.self, from: items(kind: .customForm))
            .sorted { ($0.formID.uuidString, $0.version) < ($1.formID.uuidString, $1.version) }
    }

    func save(_ form: CustomForm) throws {
        let existing = try item(kind: .customForm, id: form.id).map { try value(CustomForm.self, from: $0) }
        guard let merged = CustomFormRules.merged(form, over: existing) else {
            throw FormTemplateError.versionLocked
        }
        try upsert(merged)
        try commit()
    }

    func customFormDrafts() throws -> [CustomFormDraft] {
        try values(CustomFormDraft.self, from: items(kind: .customFormDraft))
            .sorted { $0.id.uuidString < $1.id.uuidString }
    }

    func save(_ draft: CustomFormDraft) throws {
        try upsert(draft)
        try commit()
    }

    func deleteCustomFormDraft(formID: UUID) throws {
        guard let item = try item(kind: .customFormDraft, id: formID) else { return }
        delete([item])
        try commit()
    }

    func deleteCustomForm(formID: UUID) throws {
        let stored = try items(kind: .customForm, ownerID: formID)
        guard !stored.isEmpty else { return }
        // Links and answers are counted without opening them, so one that cannot be read still counts.
        let links = try items(kind: .formLink).count { $0.secondaryID == formID }
        let answers = try items(kind: .formResponse).count { $0.secondaryID == formID }
        // A version that cannot be read may have been sent: reading it throws and nothing is deleted.
        let versions = try stored.map { try value(CustomForm.self, from: $0) }
        guard CustomFormRules.canDelete(versions: versions, links: links, answers: answers) else {
            throw FormTemplateError.inUse
        }
        let draft = try item(kind: .customFormDraft, id: formID)
        delete(stored + [draft].compactMap(\.self))
        try commit()
    }
}
