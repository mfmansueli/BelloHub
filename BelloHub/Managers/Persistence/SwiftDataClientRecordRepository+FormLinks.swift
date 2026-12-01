//
//  SwiftDataClientRecordRepository+FormLinks.swift
//  BelloHub
//

import Foundation

extension SwiftDataClientRecordRepository {
    func formLinks() throws -> [FormLink] {
        try values(FormLink.self, from: items(kind: .formLink))
            .sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }

    func save(_ link: FormLink) throws {
        try upsert(link)
        try commit()
    }

    func deleteFormLink(id: UUID) throws {
        guard let item = try item(kind: .formLink, id: id) else { return }
        delete([item])
        try commit()
    }

    func formResponses(for clientID: UUID) throws -> [FormResponse] {
        Self.newestFirst(try values(FormResponse.self, from: items(kind: .formResponse, ownerID: clientID)))
    }

    func newFormResponses() throws -> [FormResponse] {
        Self.newestFirst(try values(FormResponse.self, from: items(kind: .formResponse)).filter(\.isNew))
    }

    @discardableResult
    func importFormResponse(_ response: FormResponse) throws -> Bool {
        let kept = try values(FormResponse.self, from: items(kind: .formResponse, ownerID: response.clientID))
        guard !kept.contains(where: { $0.sourceItemID == response.sourceItemID }) else { return false }
        try upsert(response)
        try commit()
        return true
    }

    func update(_ response: FormResponse) throws {
        guard let item = try item(kind: .formResponse, id: response.id) else { throw VaultRepositoryError.notFound }
        var updated = response
        updated.answers = try value(FormResponse.self, from: item).answers
        try upsert(updated)
        try commit()
    }

    func formResponseCounts() throws -> [UUID: Int] {
        try values(FormResponse.self, from: items(kind: .formResponse))
            .reduce(into: [:]) { counts, response in counts[response.formID, default: 0] += 1 }
    }

    private static func newestFirst(_ responses: [FormResponse]) -> [FormResponse] {
        responses.sorted { ($0.receivedAt, $0.id.uuidString) > ($1.receivedAt, $1.id.uuidString) }
    }
}
