//
//  MailboxAlerts.swift
//  BelloHub
//

import Foundation

/// The sealed-mailbox part of the Alerts tab (docs/06 section 3.5): what her clients sent through their links and the
/// phone opened (check-ins, copy and deletion requests), items that could not be opened or not matched yet, and the
/// health forms imported since she last looked. Each message names its client when the phone (or she) worked it out
/// (`MailboxClientMatch`), so its card can lead to the record and the next step; every card still ends with an
/// action that acknowledges the item, so a client's request is never left unanswered on the server. Oldest first.
/// Pure.
struct MailboxAlerts: Equatable, Sendable {
    /// Whose a message is: her client and, for a check-in, the visit it is about. Her name is shown inside the app
    /// only, never on the lock screen.
    struct Who: Equatable, Sendable {
        let clientID: UUID
        let name: String
        var appointmentID: UUID?
        var serviceID: UUID?
        var serviceName: String?
        var visitStart: Date?
    }

    enum Item: Identifiable, Equatable, Sendable {
        /// The photo is the JPEG the client attached, opened from the sealed envelope and held in memory only.
        case checkin(id: String, feeling: Feeling, note: String?, photo: Data?, who: Who?)
        case dataRequest(id: String, isDeletion: Bool, name: String, phone: String, note: String?, who: Who?)
        /// It did not open or did not read: the client has to send it again.
        case unopened(id: String)
        /// It opened, but no booking or client on the phone matches it yet; it is retried on every sync. A health form
        /// can also be put into the record of the client she chooses.
        case unmatched(id: String, isForm: Bool)

        var id: String {
            switch self {
            case .checkin(let id, _, _, _, _), .dataRequest(let id, _, _, _, _, _), .unopened(let id),
                 .unmatched(let id, _): id
            }
        }

        /// Messages are marked handled; undecryptable items are dismissed (both acknowledge the server item).
        var isMessage: Bool {
            switch self {
            case .checkin, .dataRequest: true
            case .unopened, .unmatched: false
            }
        }
    }

    /// How she feels after the visit, as the page sends it; anything unknown reads as "okay".
    enum Feeling: String, Sendable {
        case good, okay, irritated, reaction

        /// Something she may want to act on: the card leads to the reaction note and a check visit.
        var needsAttention: Bool { self == .irritated || self == .reaction }
    }

    /// A health form added to a client's record and not seen yet.
    struct Imported: Identifiable, Equatable, Sendable {
        /// The mailbox item id.
        let id: String
        let clientID: UUID
        /// Nil when the client is no longer in her lists.
        let name: String?
    }

    let items: [Item]
    let imported: [Imported]

    /// Health forms imported and not yet seen.
    var importedCount: Int { imported.count }

    var isEmpty: Bool { items.isEmpty && imported.isEmpty }

    static let empty = MailboxAlerts(items: [], imported: [])

    /// `clientNames` are her clients' names by id: a match to a client who is gone (her data was deleted) names nobody.
    static func make(
        messages: [MailboxMessage], undecryptable: [UndecryptableItem], imports: [HealthFormImport],
        clientNames: [UUID: String] = [:]
    ) -> MailboxAlerts {
        let opened = messages.sorted { ($0.receivedAt, $0.id) < ($1.receivedAt, $1.id) }
            .map { item(for: $0, names: clientNames) }
        let failed = undecryptable.sorted { ($0.at, $0.id) < ($1.at, $1.id) }.map { entry -> Item in
            entry.reason == .unmatched
                ? .unmatched(id: entry.id, isForm: entry.kind == .intake) : .unopened(id: entry.id)
        }
        let forms = imports.sorted { ($0.at, $0.id) < ($1.at, $1.id) }.map {
            Imported(id: $0.id, clientID: $0.clientID, name: clientNames[$0.clientID])
        }
        return MailboxAlerts(items: opened + failed, imported: forms)
    }

    // MARK: - Private

    private static func item(for message: MailboxMessage, names: [UUID: String]) -> Item {
        let who = message.match.flatMap { match in
            names[match.clientID].map {
                Who(
                    clientID: match.clientID, name: $0, appointmentID: match.appointmentID, serviceID: match.serviceID,
                    serviceName: match.serviceName, visitStart: match.visitStart
                )
            }
        }
        switch message.content {
        case .checkin(let feeling, let note, let photo):
            return .checkin(
                id: message.id, feeling: Feeling(rawValue: feeling) ?? .okay, note: cleaned(note), photo: photo,
                who: who
            )
        case .dataRequest(let request, let name, let phone, let note):
            return .dataRequest(
                id: message.id, isDeletion: request == "delete", name: name, phone: phone, note: cleaned(note),
                who: who
            )
        }
    }

    private static func cleaned(_ note: String?) -> String? {
        guard let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed
    }
}
