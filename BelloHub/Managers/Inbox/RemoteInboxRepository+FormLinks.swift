//
//  RemoteInboxRepository+FormLinks.swift
//  BelloHub
//

import Foundation

/// D132: her individual form links on the server (`docs/plans/forms-link-contract.md`).
extension RemoteInboxRepository {
    func createFormLink(linkId: String, form: PublicForm?) async throws -> FormLinkAddress {
        let answer: FormLinkCreated = try await perform("createFormLink", FormLinkRequest(linkId: linkId, form: form))
        guard let url = URL(string: answer.url), url.scheme == "https" else { throw BookingRepositoryError.rejected }
        return FormLinkAddress(url: url, expiresAt: answer.expiresAt)
    }

    func cancelFormLink(linkId: String) async throws {
        let _: FormLinkAcknowledged = try await perform("cancelFormLink", FormLinkIDRequest(linkId: linkId))
    }
}

/// No `form` key at all for the health form (the contract's optional field, not a null).
private struct FormLinkRequest: Encodable {
    let linkId: String
    let form: PublicForm?

    private enum CodingKeys: String, CodingKey { case linkId, form }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(linkId, forKey: .linkId)
        try container.encodeIfPresent(form, forKey: .form)
    }
}

private struct FormLinkIDRequest: Encodable { let linkId: String }

private struct FormLinkCreated: Decodable {
    let url: String
    let expiresAt: Date
}

private struct FormLinkAcknowledged: Decodable { let ok: Bool }
