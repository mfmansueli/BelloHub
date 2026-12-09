//
//  RefusingFormDrafts.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A vault that reads her forms and refuses to keep a draft (a locked iPhone, a full disk).
struct RefusingFormDrafts: CustomFormRepository {
    struct Refused: Error {}

    func customForms() async throws -> [CustomForm] { [] }
    func save(_ form: CustomForm) async throws { throw Refused() }
    func customFormDrafts() async throws -> [CustomFormDraft] { [] }
    func save(_ draft: CustomFormDraft) async throws { throw Refused() }
    func deleteCustomFormDraft(formID: UUID) async throws { throw Refused() }
    func deleteCustomForm(formID: UUID) async throws { throw Refused() }
    func consentPage(sha256: String) async throws -> ConsentPageImage? { nil }
    func save(_ page: ConsentPageImage) async throws { throw Refused() }
}
