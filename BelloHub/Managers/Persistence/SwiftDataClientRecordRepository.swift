//
//  SwiftDataClientRecordRepository.swift
//  BelloHub
//

import Foundation
import os
import SwiftData

/// The vault on SwiftData (synced by CloudKit when the container is built with a CloudKit database). It is the only
/// place that reads and writes the store and the only place that encrypts and decrypts sensitive fields.
/// An actor with its own `ModelContext`: domain values cross the boundary as `Sendable` structs, never `@Model`
/// instances (docs/04-ARCHITECTURE.md section 6).
actor SwiftDataClientRecordRepository: ModelActor, ClientRecordRepository {
    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    let codec: VaultFieldCodec
    let clock: @Sendable () -> Date
    /// Deletes the synced zone when her account is deleted (`wipeEverything(.accountDeleted)`).
    let zoneEraser: any SyncedZoneErasing
    let changes = VaultChangeBroadcaster()
    /// Whether a kind whose every item fails to open fails the read (the default) or leaves them out (D201).
    nonisolated let readPolicy: VaultReadPolicy
    /// This install, on every version of a record it saves (D209).
    let device: String
    /// Reloads the vault's lists when her other iPhone's changes arrive through CloudKit (nil when sync is off).
    private let importRelay: Task<Void, Never>?
    let logger = Logger(subsystem: "app.bellohub", category: "vault")

    init(
        modelContainer: ModelContainer,
        codec: VaultFieldCodec,
        clock: @escaping @Sendable () -> Date = { Date() },
        zoneEraser: any SyncedZoneErasing = CloudKitZoneEraser(),
        readPolicy: VaultReadPolicy = VaultReadPolicy(),
        device: String = VaultDevice.id()
    ) {
        self.modelContainer = modelContainer
        self.device = device
        self.readPolicy = readPolicy
        self.modelExecutor = DefaultSerialModelExecutor(modelContext: ModelContext(modelContainer))
        self.codec = codec
        self.clock = clock
        self.zoneEraser = zoneEraser
        let syncs = modelContainer.configurations.contains { $0.cloudKitContainerIdentifier != nil }
        importRelay = syncs ? CloudKitImportRelay.start(notifying: changes) : nil
    }

    deinit {
        importRelay?.cancel()
    }

    /// The CloudKit container the store mirrors to, nil when it stays on this iPhone.
    nonisolated var cloudKitContainerID: String? {
        modelContainer.configurations.lazy.compactMap(\.cloudKitContainerIdentifier).first
    }

    nonisolated var syncsWithICloud: Bool { cloudKitContainerID != nil }

    // MARK: - Generic access (used by the protocol extensions)

    /// Two devices can each write the same record (her booking setup, her profile) before either has the other's, and
    /// iCloud then keeps both copies: the newest one this key opens is the record, on every device (D205).
    func item(kind: VaultKind, id: UUID) throws -> VaultItem? {
        let raw = kind.rawValue
        let found = try copies(kind: kind, id: id)
        guard found.count > 1 else { return found.first }
        return VaultDuplicates.newestReadable(found) { [codec] item in
            guard let sealed = item.sealed else { return true }
            do {
                _ = try codec.openData(sealed, model: raw, id: item.id, field: "sensitive")
                return true
            } catch is VaultError {
                // Locked: nothing opens, so nothing is left out; the read fails as before.
                return true
            } catch {
                return false
            }
        }
    }

    /// Every stored copy of one record (D205): what a delete removes, so an older copy never comes back in its place.
    func copies(kind: VaultKind, id: UUID) throws -> [VaultItem] {
        let raw = kind.rawValue
        return try modelContext.fetch(
            FetchDescriptor<VaultItem>(predicate: #Predicate { $0.kindRaw == raw && $0.id == id })
        )
    }

    func items(kind: VaultKind) throws -> [VaultItem] {
        let raw = kind.rawValue
        return try modelContext.fetch(FetchDescriptor<VaultItem>(predicate: #Predicate { $0.kindRaw == raw }))
    }

    func items(kind: VaultKind, ownerID: UUID) throws -> [VaultItem] {
        let raw = kind.rawValue
        return try modelContext.fetch(FetchDescriptor<VaultItem>(
            predicate: #Predicate { $0.kindRaw == raw && $0.ownerID == ownerID }
        ))
    }

    /// Decodes a stored item. Throws `VaultError.locked` while the app is locked and `VaultRepositoryError.unreadable`
    /// for anything else that cannot be read back.
    func value<Value: VaultStorable>(_ type: Value.Type, from item: VaultItem) throws -> Value {
        do {
            let sensitive = try item.sealed.map {
                try codec.openData($0, model: Value.kind.rawValue, id: item.id, field: "sensitive")
            }
            return try VaultCoding.merge(type, plain: item.plain, sensitive: sensitive)
        } catch let error as VaultError {
            throw error
        } catch {
            logger.error("unreadable kind=\(Value.kind.rawValue, privacy: .public) id=\(item.id, privacy: .public)")
            throw VaultRepositoryError.unreadable
        }
    }

    /// Decodes every item, leaving out the ones that cannot be read so one damaged record never hides the rest.
    /// A locked vault fails the whole call (nothing can be read), and so does a vault where **every** item is
    /// unreadable (the wrong key): that must never look like an empty vault. Unless she chose to go on with this key
    /// (`readPolicy`, D201): then they are left out like any damaged record.
    func values<Value: VaultStorable>(_ type: Value.Type, from items: [VaultItem]) throws -> [Value] {
        var unreadable = 0
        var kept: [UUID: (at: Date, value: Value)] = [:]
        var order: [UUID] = []
        for item in items {
            do {
                let decoded = try value(type, from: item)
                // Of two copies of one record (two devices wrote it before either had the other's, D205), the newest
                // readable one is the record; the list keeps the store's order.
                if let current = kept[item.id] {
                    if item.updatedAt > current.at { kept[item.id] = (item.updatedAt, decoded) }
                } else {
                    kept[item.id] = (item.updatedAt, decoded)
                    order.append(item.id)
                }
            } catch VaultRepositoryError.unreadable {
                unreadable += 1
            }
        }
        let decoded = order.compactMap { kept[$0]?.value }
        if !items.isEmpty && unreadable == items.count && !readPolicy.skipsUnreadable {
            throw VaultRepositoryError.unreadable
        }
        return decoded
    }

    /// Inserts or updates the item for `value`. Returns true when it was inserted. A `starter` (written by the app,
    /// not by her) is inserted dated a century back so any copy of hers wins over it (`VaultDuplicates`, D207); a
    /// starter never replaces a record that is already stored.
    @discardableResult
    func upsert<Value: VaultStorable>(_ value: Value, createdAt: Date? = nil, starter: Bool = false) throws -> Bool {
        let (plain, sensitive) = try VaultCoding.split(value)
        let sealed = try sensitive.map {
            try codec.sealData($0, model: Value.kind.rawValue, id: value.id, field: "sensitive")
        }
        let now = clock()
        let existing = try item(kind: Value.kind, id: value.id)
        if starter, existing != nil { return false }
        let target = existing ?? VaultItem(id: value.id, kindRaw: Value.kind.rawValue, createdAt: createdAt ?? now,
                                            updatedAt: now)
        if existing == nil { modelContext.insert(target) }
        let index = value.index
        target.ownerID = index.ownerID
        target.secondaryID = index.secondaryID
        target.dateA = index.dateA
        target.dateB = index.dateB
        target.textKey = index.textKey
        target.statusRaw = index.statusRaw
        target.plain = plain
        target.sealed = sealed
        target.updatedAt = starter ? VaultDuplicates.starterDate(at: now) : now
        return existing == nil
    }

    /// An actor call runs after the ones already queued, so returning means they ran.
    func drainWrites() {}

    /// Saves what was changed, all or nothing: a save that failed is undone in memory too, or the next one would store
    /// it later, after she was told it was not kept.
    func commit() throws {
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
        changes.notify()
    }

    func delete(_ items: [VaultItem]) {
        items.forEach { modelContext.delete($0) }
    }

    /// Deletes a record with every copy of it (D205).
    func deleteEveryCopy(kind: VaultKind, id: UUID) throws {
        delete(try copies(kind: kind, id: id))
    }

    func deleteItems(kind: VaultKind, ownerID: UUID) throws {
        delete(try items(kind: kind, ownerID: ownerID))
    }
}
