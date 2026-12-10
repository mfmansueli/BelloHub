//
//  MailboxAlerts.swift
//  BelloHub
//

import Foundation

/// The sealed-mailbox part of the Alerts tab (docs/06 section 3.5): what her clients sent through their links and the
/// phone opened (check-ins, copy and deletion requests), items that could not be opened or not matched yet, and the
/// health forms imported since she last looked. Each message names its client when the phone (or she) worked it out
/// (`MailboxClientMatch`), so its row can lead to the record and the next step; every row still ends with an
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
        /// Her number on file: the only one "Tell {name}" writes to (SEC-04).
        var phoneE164: String?
    }

    enum Item: Identifiable, Equatable, Sendable {
        /// The photo is the JPEG the client attached, opened from the sealed envelope and held in memory only.
        /// `likely` (D82): nobody for sure, but it looks like this client; she confirms before anything is kept.
        case checkin(id: String, feeling: Feeling, note: String?, photo: Data?, who: Who?, likely: Who? = nil)
        /// `phone` is the number the client typed, shown as typed; `numberMismatch` (SEC-04): it is neither the
        /// client's number nor the booking's, so the row offers no answer.
        case dataRequest(
            id: String, isDeletion: Bool, name: String, phone: String, note: String?, who: Who?, likely: Who? = nil,
            numberMismatch: Bool = false
        )
        /// It did not open or did not read: the client has to send it again.
        case unopened(id: String)
        /// It opened, but no booking or client on the phone matches it yet; it is retried on every sync. A health form
        /// can also be put into the record of the client she chooses, or of the one it looks like once she confirms.
        case unmatched(id: String, isForm: Bool, likely: Who? = nil)

        var id: String {
            switch self {
            case .checkin(let id, _, _, _, _, _), .dataRequest(let id, _, _, _, _, _, _, _), .unopened(let id),
                 .unmatched(let id, _, _): id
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

    /// How the client feels after the visit, as the page sends it; anything unknown reads as "okay".
    typealias Feeling = CheckinFeeling

    /// A health form added to a client's record and not seen yet.
    struct Imported: Identifiable, Equatable, Sendable {
        /// The mailbox item id.
        let id: String
        let clientID: UUID
        /// The health form it added, which its Open shows (D173).
        let formID: UUID
        /// Nil when the client is no longer in her lists.
        let name: String?
    }

    /// D206: a photo a client sent that waits for her: "Use the new photo?" for her client for sure (`isSure`), "Is
    /// this {client}?" for one it only looks like. Quiet: never counted on the tab's badge (D67).
    struct Photo: Identifiable, Equatable, Sendable {
        /// The mailbox item id.
        let id: String
        let who: Who
        let isSure: Bool
    }

    let items: [Item]
    let imported: [Imported]
    var photos: [Photo] = []

    /// Health forms imported and not yet seen.
    var importedCount: Int { imported.count }

    var isEmpty: Bool { items.isEmpty && imported.isEmpty && photos.isEmpty }

    /// Rows of "From your clients": the imported health forms are under "Answers to review" (P6, F12).
    var hasRows: Bool { !items.isEmpty || !photos.isEmpty }

    static let empty = MailboxAlerts(items: [], imported: [])

    /// `clientNames` are her clients' names by id: a match to a client who is gone (her data was deleted) names nobody.
    /// `clientPhones`, her clients' numbers on file by id.
    static func make(
        messages: [MailboxMessage], undecryptable: [UndecryptableItem], imports: [HealthFormImport],
        clientNames: [UUID: String] = [:], clientPhones: [UUID: String] = [:], photoOffers: [ClientPhotoOffer] = []
    ) -> MailboxAlerts {
        let opened = messages.sorted { ($0.receivedAt, $0.id) < ($1.receivedAt, $1.id) }
            .map { item(for: $0, names: clientNames, phones: clientPhones) }
        // D132: an answer to a form link this iPhone does not know yet waits silently (the vault syncs the link from
        // her other iPhone, or the item lapses): there is no client to choose for it.
        let failed = undecryptable.filter { !($0.kind == .form && $0.reason == .unmatched) }
            .sorted { ($0.at, $0.id) < ($1.at, $1.id) }.map { entry -> Item in
            guard entry.reason == .unmatched else { return .unopened(id: entry.id) }
            let isForm = entry.kind == .intake
            let likely = isForm
                ? entry.likelyClientID.flatMap { who(MailboxClientMatch(clientID: $0), clientNames, clientPhones) }
                : nil
            return .unmatched(id: entry.id, isForm: isForm, likely: likely)
        }
        let forms = imports.sorted { ($0.at, $0.id) < ($1.at, $1.id) }.map {
            Imported(id: $0.id, clientID: $0.clientID, formID: $0.formID, name: clientNames[$0.clientID])
        }
        // A photo for a client who is gone (her data was deleted) names nobody: it lapses on the server.
        let photos = photoOffers.sorted { ($0.receivedAt, $0.id) < ($1.receivedAt, $1.id) }.compactMap { offer in
            who(MailboxClientMatch(clientID: offer.clientID), clientNames, clientPhones)
                .map { Photo(id: offer.id, who: $0, isSure: offer.isSure) }
        }
        return MailboxAlerts(items: opened + failed, imported: forms, photos: photos)
    }

    // MARK: - Private

    private static func item(for message: MailboxMessage, names: [UUID: String], phones: [UUID: String]) -> Item {
        let sure = message.match.flatMap { who($0, names, phones) }
        let likely = message.likely.flatMap { who($0, names, phones) }
        switch message.content {
        case .checkin(let feeling, let note, let photo):
            return .checkin(
                id: message.id, feeling: Feeling(rawValue: feeling) ?? .okay, note: cleaned(note), photo: photo,
                who: sure, likely: likely
            )
        case .dataRequest(let request, let name, let phone, let note):
            return .dataRequest(
                id: message.id, isDeletion: request == "delete", name: name, phone: phone, note: cleaned(note),
                who: sure, likely: likely, numberMismatch: message.numberMismatch
            )
        }
    }

    private static func who(_ match: MailboxClientMatch, _ names: [UUID: String], _ phones: [UUID: String]) -> Who? {
        names[match.clientID].map {
            Who(
                clientID: match.clientID, name: $0, appointmentID: match.appointmentID, serviceID: match.serviceID,
                serviceName: match.serviceName, visitStart: match.visitStart, phoneE164: phones[match.clientID]
            )
        }
    }

    private static func cleaned(_ note: String?) -> String? {
        guard let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed
    }
}
