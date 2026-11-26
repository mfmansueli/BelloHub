//
//  VaultService.swift
//  BelloHub
//

import Foundation
import Observation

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

    /// Tries to open the store again after it failed (ENTRY-08: a full disk freed, a locked file released). Never
    /// replaces a store that is open. True when the vault is available afterwards.
    @discardableResult
    func reopen() -> Bool {
        guard repository == nil, let open else { return isAvailable }
        repository = open()
        return isAvailable
    }

    /// The real vault on SwiftData. CloudKit stays off until the schema is deployed (human task H2); passing the
    /// container id here is all that turns sync on.
    static func live(keyManager: KeyManager, cloudKitContainerID: String? = nil) -> VaultService {
        let open: @MainActor () -> (any ClientRecordRepository)? = {
            guard let container = try? VaultContainerFactory.make(
                storage: .standard, cloudKitContainerID: cloudKitContainerID
            ) else { return nil }
            return SwiftDataClientRecordRepository(
                modelContainer: container, codec: VaultFieldCodec(keys: keyManager.keyProvider)
            )
        }
        return VaultService(repository: open(), open: open)
    }
}
