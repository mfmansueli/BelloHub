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
}
