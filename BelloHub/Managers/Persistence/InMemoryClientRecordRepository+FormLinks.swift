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

    mutating func removeClient(_ clientID: UUID) {
        linksByID = linksByID.filter { $0.value.clientID != clientID }
        responsesByID = responsesByID.filter { $0.value.clientID != clientID }
    }

    mutating func moveClient(from mergedID: UUID, to keptID: UUID) {
        for (id, link) in linksByID where link.clientID == mergedID { linksByID[id]?.clientID = keptID }
        for (id, response) in responsesByID where response.clientID == mergedID {
            responsesByID[id]?.clientID = keptID
        }
    }
}

extension InMemoryClientRecordRepository {
    func formLinks() -> [FormLink] {
        formLinkMemory.linksByID.values.sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }

    func save(_ link: FormLink) {
        formLinkMemory.linksByID[link.id] = link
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

    @discardableResult
    func importFormResponse(_ response: FormResponse) -> Bool {
        guard !formLinkMemory.responsesByID.values.contains(where: { $0.sourceItemID == response.sourceItemID })
        else { return false }
        formLinkMemory.responsesByID[response.id] = response
        changes.notify()
        return true
    }

    func update(_ response: FormResponse) throws {
        guard let kept = formLinkMemory.responsesByID[response.id] else { throw VaultRepositoryError.notFound }
        var updated = response
        updated.answers = kept.answers
        formLinkMemory.responsesByID[response.id] = updated
        changes.notify()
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
