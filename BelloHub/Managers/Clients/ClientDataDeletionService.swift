//
//  ClientDataDeletionService.swift
//  BelloHub
//

import Foundation
import Observation

/// Deleting a client's data when she asks (D30, product rule 8): everything on the phone goes at once (the vault's
/// cascade: visits, records, photos, forms, consents, plans; the registration-ledger entry stays, D42), and the server
/// is told to forget her through the `OutboundQueue`, so the request survives being offline or a relaunch and is
/// retried until the server took it. Created with the inbox Services and read with `@Environment`.
@MainActor
@Observable
final class ClientDataDeletionService {
    private(set) var isDeleting = false
    /// What the session still holds about the client goes too: the answers and the links in memory (wired with them).
    @ObservationIgnored var clientDeleted: (@MainActor () -> Void)?

    @ObservationIgnored private let vault: VaultService
    @ObservationIgnored private let queue: OutboundQueue
    @ObservationIgnored private let readLinks: @MainActor (any ClientRecordRepository) async throws -> [FormLink]

    init(
        vault: VaultService, queue: OutboundQueue,
        readLinks: @escaping @MainActor (any ClientRecordRepository) async throws -> [FormLink] = {
            try await $0.formLinks()
        }
    ) {
        self.vault = vault
        self.queue = queue
        self.readLinks = readLinks
    }

    /// Her appointments, as the vault has them, for the confirmation to name the ones still to come (CLI-12): deleting
    /// removes them too, and the client is not told. Nil when the vault cannot be read, so the confirmation says it
    /// could not check instead of reading as "none to come" (toasts.md 4.3, C12).
    func appointments(of clientID: UUID) async -> [Appointment]? {
        guard let repository = vault.repository else { return nil }
        return try? await repository.appointments(for: clientID)
    }

    /// The queue already waits for the network: a server deletion queued now goes out when she is back online.
    var waitsForNetwork: Bool { queue.waitsForNetwork }

    /// Deletes her on the phone, then queues the server deletion and returns the queued actions' ids (empty when the
    /// server never had her), so a data request can wait for the server's confirmation (D74). Throws when the vault
    /// could not delete, or her form links could not be read (nothing is deleted or queued then: the server keeps her
    /// as long as the phone does, and no link of hers stays open unseen).
    @discardableResult
    func deleteClientData(clientID: UUID) async throws -> [UUID] {
        guard !isDeleting else { return [] }
        guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
        isDeleting = true
        defer { isDeleting = false }
        let client = try await repository.client(id: clientID)
        let bookingIDs = try await repository.appointments(for: clientID).compactMap(\.bookingID)
        // D132: her form links stop working too. They hold nothing about the client on the server, but a link that
        // opens for a deleted client would file an answer nowhere.
        let linkIDs = try await readLinks(repository).filter { $0.clientID == clientID }.map(\.wireID)
        try await repository.deleteClient(id: clientID)
        clientDeleted?()
        for linkID in linkIDs { queue.enqueue(.cancelFormLink(linkId: linkID)) }
        // D188: and the server deletes the links with the photos, files and answers they brought.
        for action in ClientServerDeletionPlan.linkActions(formLinkIDs: linkIDs) { queue.enqueue(action) }
        return ClientServerDeletionPlan.actions(phone: client?.phoneE164, bookingIDs: bookingIDs).map { action in
            queue.enqueue(action).id
        }
    }
}
