//
//  CustomFormRepository.swift
//  BelloHub
//

import Foundation

/// Her own forms (Pro, D121), every version of each. They live only in the vault, like the health form templates.
/// Composed into `ClientRecordRepository` like the other focused protocols.
/// The pages of her consent documents (D227) are hers too (`ConsentPageRepository`).
protocol CustomFormRepository: ConsentPageRepository {
    /// Every stored version of every form, by form and then version.
    func customForms() async throws -> [CustomForm]

    /// Stores a version. A **used** version keeps its questions, values and ranges: saving it with others throws
    /// `FormTemplateError.versionLocked` (save the next version instead, `CustomFormRules.edited`). Its title and
    /// description may change, and its `usedAt` is never cleared (`CustomFormRules.merged`).
    func save(_ form: CustomForm) async throws

    /// What she is building and has not saved, one per form.
    func customFormDrafts() async throws -> [CustomFormDraft]
    /// Keeps the draft over the one its form had.
    func save(_ draft: CustomFormDraft) async throws
    /// She saved the form or discarded the draft. Deleting one that is gone is a no-op.
    func deleteCustomFormDraft(formID: UUID) async throws
    /// Deletes a form that was never sent: every version and its draft, nothing else. Checked in the same write: a used
    /// version, a link or an answer throws `FormTemplateError.inUse`, and what cannot be read throws too. Deleting one
    /// that is gone is a no-op.
    func deleteCustomForm(formID: UUID) async throws
}
