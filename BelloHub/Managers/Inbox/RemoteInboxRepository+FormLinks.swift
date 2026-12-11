//
//  RemoteInboxRepository+FormLinks.swift
//  BelloHub
//

import Foundation

/// D132: her individual form links on the server (`docs/plans/forms-link-contract.md`).
extension RemoteInboxRepository {
    func createFormLink(
        linkId: String, content: FormLinkContent, visit: FormLinkVisit?, asksWhatChanged: Bool
    ) async throws -> FormLinkAddress {
        let request = FormLinkRequest(
            linkId: linkId, content: content, visit: visit, update: asksWhatChanged && content == .health
        )
        let answer: FormLinkCreated = try await perform("createFormLink", request)
        guard let url = URL(string: answer.url), url.scheme == "https" else { throw BookingRepositoryError.rejected }
        return FormLinkAddress(url: url, expiresAt: answer.expiresAt)
    }

    func cancelFormLink(linkId: String) async throws {
        let _: FormLinkAcknowledged = try await perform("cancelFormLink", FormLinkIDRequest(linkId: linkId))
    }

    func formLinkOpenings(linkIds: [String]) async throws -> [String: Date] {
        let answer: FormLinkOpens = try await perform("getFormLinkOpens", FormLinkIDsRequest(linkIds: linkIds))
        return Dictionary(answer.links.map { ($0.linkId.lowercased(), $0.openedAt) }) { first, second in
            min(first, second)
        }
    }
}

/// Only the keys that apply: no `form` or `consent` key at all for the health form, and no `visit` without one (the
/// contract's optional fields, never a null, which the strict schema refuses).
private struct FormLinkRequest: Encodable {
    let linkId: String
    let content: FormLinkContent
    let visit: FormLinkVisit?
    /// W9: only on a health link, and only when true (the server takes `true` or no key).
    let update: Bool

    private enum CodingKeys: String, CodingKey { case linkId, form, consent, visit, update }

    /// The visit as the server takes it: a start and her time zone, never the appointment's id.
    private struct Visit: Encodable {
        let startsAt: Date
        let timeZone: String
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(linkId, forKey: .linkId)
        try container.encodeIfPresent(content.form, forKey: .form)
        try container.encodeIfPresent(content.consent, forKey: .consent)
        try container.encodeIfPresent(
            visit.map { Visit(startsAt: $0.startsAt, timeZone: $0.timeZoneID) }, forKey: .visit
        )
        if update { try container.encode(true, forKey: .update) }
    }
}

private struct FormLinkIDRequest: Encodable { let linkId: String }

private struct FormLinkIDsRequest: Encodable { let linkIds: [String] }

private struct FormLinkOpens: Decodable {
    struct Opened: Decodable {
        let linkId: String
        let openedAt: Date
    }

    let links: [Opened]
}

private struct FormLinkCreated: Decodable {
    let url: String
    let expiresAt: Date
}

private struct FormLinkAcknowledged: Decodable { let ok: Bool }
