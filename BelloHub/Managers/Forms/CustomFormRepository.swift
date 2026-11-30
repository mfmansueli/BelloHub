//
//  CustomFormRepository.swift
//  BelloHub
//

import Foundation

/// Her own forms (Pro, D121), every version of each. They live only in the vault, like the health form templates.
/// Composed into `ClientRecordRepository` like the other focused protocols.
protocol CustomFormRepository: Sendable {
    /// Every stored version of every form, by form and then version.
    func customForms() async throws -> [CustomForm]

    /// Stores a version. A **used** version keeps its questions, values and ranges: saving it with others throws
    /// `FormTemplateError.versionLocked` (save the next version instead, `CustomFormRules.edited`). Its title and
    /// description may change, and its `usedAt` is never cleared (`CustomFormRules.merged`).
    func save(_ form: CustomForm) async throws
}
