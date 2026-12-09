//
//  InMemoryClientRecordRepository+FormLinks.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// The form-link tables of the in-memory vault, in one value so the actor keeps one stored property for them.
struct FormLinkMemory: Sendable {
    var linksByID: [UUID: FormLink] = [:]
    var responsesByID: [UUID: FormResponse] = [:]
    /// The client's files (D188): most arrive through a link, so they live with the links' tables.
    var filesByID: [UUID: ClientFile] = [:]
    /// The pages of her consent documents (D227), by hash: hers, not a client's, so no client removes them.
    var pagesBySHA: [String: ConsentPageImage] = [:]

    mutating func removeClient(_ clientID: UUID) {
        linksByID = linksByID.filter { $0.value.clientID != clientID }
        responsesByID = responsesByID.filter { $0.value.clientID != clientID }
        filesByID = filesByID.filter { $0.value.clientID != clientID }
    }

    mutating func moveClient(from mergedID: UUID, to keptID: UUID) {
        for (id, link) in linksByID where link.clientID == mergedID { linksByID[id]?.clientID = keptID }
        for (id, response) in responsesByID where response.clientID == mergedID {
            responsesByID[id]?.clientID = keptID
        }
        for (id, file) in filesByID where file.clientID == mergedID { filesByID[id]?.clientID = keptID }
    }
}

extension InMemoryClientRecordRepository {
    func formLinks() -> [FormLink] {
        formLinkMemory.linksByID.values.sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }

    func save(_ link: FormLink) {
        formLinkMemory.linksByID[link.id] = formLinkMemory.linksByID[link.id].map {
            FormLinkRules.merged(link, over: $0)
        } ?? link
        changes.notify()
    }

    func deleteFormLink(id: UUID) {
        guard formLinkMemory.linksByID.removeValue(forKey: id) != nil else { return }
        changes.notify()
    }

    func formResponses(for clientID: UUID) -> [FormResponse] {
        Self.newestFirst(formLinkMemory.responsesByID.values.filter { $0.clientID == clientID })
    }

    func newFormResponses() -> [FormResponse] {
        Self.newestFirst(formLinkMemory.responsesByID.values.filter(\.isNew))
    }

    func formResponses(toForm formID: UUID) -> [FormResponse] {
        Self.newestFirst(formLinkMemory.responsesByID.values.filter { $0.formID == formID })
    }

    @discardableResult
    func importFormResponse(_ response: FormResponse) -> Bool {
        guard !formLinkMemory.responsesByID.values.contains(where: { $0.sourceItemID == response.sourceItemID })
        else { return false }
        formLinkMemory.responsesByID[response.id] = response
        changes.notify()
        return true
    }

    @discardableResult
    func update(_ response: FormResponse, basedOn base: FormResponse) throws -> FormResponse {
        guard let kept = formLinkMemory.responsesByID[response.id] else { throw VaultRepositoryError.notFound }
        let updated = FormReviewRules.merged(response, basedOn: base, over: kept)
        formLinkMemory.responsesByID[response.id] = updated
        changes.notify()
        return updated
    }

    func apply(_ update: FormFieldUpdate, clientID: UUID, responseID: UUID) throws -> FormFieldUpdateOutcome {
        guard let client = clientsByID[clientID], let response = formLinkMemory.responsesByID[responseID],
              response.clientID == clientID else { throw VaultRepositoryError.notFound }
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
        clientsByID[clientID] = updated
        formLinkMemory.responsesByID[responseID] = recorded
        changes.notify()
        return FormFieldUpdateOutcome(client: updated, response: recorded)
    }

    func formResponseCounts() -> [UUID: Int] {
        formLinkMemory.responsesByID.values.reduce(into: [:]) { counts, response in
            counts[response.formID, default: 0] += 1
        }
    }

    private static func newestFirst(_ responses: some Sequence<FormResponse>) -> [FormResponse] {
        responses.sorted { ($0.receivedAt, $0.id.uuidString) > ($1.receivedAt, $1.id.uuidString) }
    }
}
#endif
