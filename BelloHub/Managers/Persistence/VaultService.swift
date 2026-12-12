//
//  VaultService.swift
//  BelloHub
//

import Foundation
import Observation
import SwiftData

/// Owns the vault's one door for the app session: the repository every ViewModel reads and writes through.
/// Created once at the root (CLAUDE.md section 2) and read with `@Environment(VaultService.self)`.
@MainActor
@Observable
final class VaultService {
    /// Nil when the store could not be opened; `RootView` then shows an explanation instead of the app. Services read
    /// it on each use, so a store opened later by `reopen()` reaches all of them.
    private(set) var repository: (any ClientRecordRepository)?
    /// How the store is opened, for Try again (ENTRY-08); nil when the repository was handed in ready.
    @ObservationIgnored private let open: (@MainActor () -> (any ClientRecordRepository)?)?

    init(
        repository: (any ClientRecordRepository)?, open: (@MainActor () -> (any ClientRecordRepository)?)? = nil
    ) {
        self.repository = repository
        self.open = open
    }

    var isAvailable: Bool { repository != nil }

    /// This iPhone's copy was dropped on purpose (`dropLocalCopy`): Welcome shows, not the "could not open" screen,
    /// until her next sign-in opens the store again.
    private(set) var isDropped = false

    /// The app is leaving the foreground: it stays awake until every write already asked of the vault committed, so a
    /// suspend never cuts what she just did (`VaultWriteActivity`, D216).
    func keepPendingWritesAlive() {
        guard let repository else { return }
        let activity = VaultWriteActivity.shared
        activity.begin()
        Task {
            // A tap's own task may not have reached the repository yet: let the main actor run it first.
            await Task.yield()
            await repository.drainWrites()
            activity.end()
        }
    }

    /// Tries to open the store again after it failed (ENTRY-08: a full disk freed, a locked file released). Never
    /// replaces a store that is open. True when the vault is available afterwards.
    @discardableResult
    func reopen() -> Bool {
        guard repository == nil, let open else { return isAvailable }
        isDropped = false
        repository = open()
        return isAvailable
    }

    /// D345, security checklist 1: this iPhone was removed from her account (or its request was refused). The store
    /// closes, which stops its CloudKit mirroring, and its files leave this iPhone; nothing else happens. No item is
    /// deleted (`wipeEverything` deletes item by item and CloudKit would carry every deletion to her other devices),
    /// and the synced seed stays where it is. The store opens again only through `reopen()`, at her next sign-in,
    /// when her records come back from her iCloud.
    func dropLocalCopy() {
        guard let repository else { return }
        self.repository = nil
        isDropped = true
        if repository is SwiftDataClientRecordRepository {
            for url in VaultContainerFactory.localFiles(storage: .standard) {
                try? FileManager.default.removeItem(at: url)
            }
        }
    }

    /// Whether the open store mirrors to her private iCloud (D102). False when sync is off for this build or the store
    /// had to open on this iPhone only (`openContainer`), and while the vault is unavailable.
    var syncsWithICloud: Bool {
        (repository as? SwiftDataClientRecordRepository)?.syncsWithICloud ?? false
    }

    /// The real vault on SwiftData, synced through her private CloudKit database (D2, D102: on at launch). Passing nil
    /// as the container keeps it on this iPhone only.
    static func live(keyManager: KeyManager, cloudKitContainerID: String? = VaultCloud.containerID) -> VaultService {
        let open: @MainActor () -> (any ClientRecordRepository)? = {
            guard let container = openContainer(cloudKitContainerID: cloudKitContainerID) else { return nil }
            return SwiftDataClientRecordRepository(
                modelContainer: container, codec: VaultFieldCodec(keys: keyManager.keyProvider)
            )
        }
        return VaultService(repository: open(), open: open)
    }

    /// With iCloud when it can be. A store that cannot open with CloudKit (a build signed without the iCloud
    /// entitlement) opens the same file on this iPhone only: her records must never become unreachable because sync
    /// could not start. Privacy then says sync is off (`SyncStatus.localOnly`).
    private static func openContainer(cloudKitContainerID: String?) -> ModelContainer? {
        if let cloudKitContainerID,
           let synced = try? VaultContainerFactory.make(storage: .standard, cloudKitContainerID: cloudKitContainerID) {
            return synced
        }
        return try? VaultContainerFactory.make(storage: .standard)
    }
}
