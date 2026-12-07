//
//  SwiftDataClientRecordRepository+FormLinks.swift
//  BelloHub
//

import Foundation
import SwiftData

extension SwiftDataClientRecordRepository {
    func formLinks() throws -> [FormLink] {
        try values(FormLink.self, from: items(kind: .formLink))
            .sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }

    func save(_ link: FormLink) throws {
        let stored = try item(kind: .formLink, id: link.id).map { try value(FormLink.self, from: $0) }
        try upsert(stored.map { FormLinkRules.merged(link, over: $0) } ?? link)
        try commit()
    }

    func deleteFormLink(id: UUID) throws {
        let found = try copies(kind: .formLink, id: id)
        guard !found.isEmpty else { return }
        delete(found)
        try commit()
    }

    func formResponses(for clientID: UUID) throws -> [FormResponse] {
        Self.newestFirst(try values(FormResponse.self, from: items(kind: .formResponse, ownerID: clientID)))
    }

    func newFormResponses() throws -> [FormResponse] {
        Self.newestFirst(try values(FormResponse.self, from: items(kind: .formResponse)).filter(\.isNew))
    }

    func formResponses(toForm formID: UUID) throws -> [FormResponse] {
        Self.newestFirst(try values(
            FormResponse.self, from: items(kind: .formResponse).filter { $0.secondaryID == formID }
        ))
    }

    @discardableResult
    func importFormResponse(_ response: FormResponse) throws -> Bool {
        let kept = try values(FormResponse.self, from: items(kind: .formResponse, ownerID: response.clientID))
        guard !kept.contains(where: { $0.sourceItemID == response.sourceItemID }) else { return false }
        try upsert(response)
        try commit()
        return true
    }

    @discardableResult
    func update(_ response: FormResponse, basedOn base: FormResponse) throws -> FormResponse {
        guard let item = try item(kind: .formResponse, id: response.id) else { throw VaultRepositoryError.notFound }
        let updated = FormReviewRules.merged(response, basedOn: base, over: try value(FormResponse.self, from: item))
        try upsert(updated)
        try commit()
        return updated
    }

    func apply(_ update: FormFieldUpdate, clientID: UUID, responseID: UUID) throws -> FormFieldUpdateOutcome {
        guard let clientItem = try item(kind: .client, id: clientID),
              let responseItem = try item(kind: .formResponse, id: responseID) else {
            throw VaultRepositoryError.notFound
        }
        let client = try value(Client.self, from: clientItem)
        let response = try value(FormResponse.self, from: responseItem)
        guard response.clientID == clientID else { throw VaultRepositoryError.notFound }
        if FormReviewRules.hasApplied(update, on: response) {
            return FormFieldUpdateOutcome(client: client, response: response)
        }
        let entries = client.fieldEntries ?? []
        guard FormReviewRules.isCurrent(update, stored: entries.first { $0.key == update.key }) else {
            throw FormFieldUpdateError.changedMeanwhile
        }
        var updated = client
        updated.fieldEntries = entries.writing(update.after)
        updated.updatedAt = clock()
        let recorded = FormReviewRules.recording(update, on: response)
        do {
            try upsert(updated)
            try upsert(recorded)
            try commit()
        } catch {
            // Half a write left in the context would be saved by the next commit: the field without its trail.
            modelContext.rollback()
            throw error
        }
        return FormFieldUpdateOutcome(client: updated, response: recorded)
    }

    func formResponseCounts() throws -> [UUID: Int] {
        try items(kind: .formResponse).reduce(into: [:]) { counts, item in
            guard let formID = item.secondaryID else { return }
            counts[formID, default: 0] += 1
        }
    }

    private static func newestFirst(_ responses: [FormResponse]) -> [FormResponse] {
        responses.sorted { ($0.receivedAt, $0.id.uuidString) > ($1.receivedAt, $1.id.uuidString) }
    }
}
