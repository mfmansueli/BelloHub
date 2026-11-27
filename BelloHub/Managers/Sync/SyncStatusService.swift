//
//  SyncStatusService.swift
//  BelloHub
//

import Foundation
import Observation

/// The state of the vault's iCloud sync (D102), shared through the environment: Privacy and security shows it, and Home
/// says when iCloud is full (docs/13 flow 19). One observation for the whole app (`startListening()` /
/// `stopListening()`, which resets the state, as CLAUDE.md section 2 asks). The sync follows this iPhone's iCloud
/// account, not her Bello Hub session, so it starts at launch and does not stop on sign-out.
@MainActor
@Observable
final class SyncStatusService {
    private(set) var status: SyncStatus
    private let source: any SyncEventSource
    private let account: (any ICloudAccountSource)?
    private let initial: SyncStatus
    private var listening: Task<Void, Never>?

    /// - Parameters:
    ///   - account: the iCloud account to read at launch and after each change; nil when the vault does not sync.
    ///   - initial: `.localOnly` when the vault does not sync, `.syncing` when it does.
    init(source: any SyncEventSource, account: (any ICloudAccountSource)? = nil, initial: SyncStatus = .localOnly) {
        self.source = source
        self.account = account
        self.initial = initial
        self.status = initial
    }

    // MARK: - Observation

    func startListening() {
        guard listening == nil else { return }
        let events = source.events()
        let account = self.account
        listening = Task { [weak self] in
            await self?.readAccount()
            await withTaskGroup(of: Void.self) { group in
                group.addTask { [weak self] in
                    for await event in events { await self?.apply(event) }
                }
                if let account {
                    group.addTask { [weak self] in
                        for await _ in account.changes() { await self?.readAccount() }
                    }
                }
            }
        }
    }

    func stopListening() {
        listening?.cancel()
        listening = nil
        status = initial
    }

    /// The network monitor reports a lost or regained connection (S8). Regaining it waits for the next sync event.
    func setOffline(_ isOffline: Bool) {
        if isOffline {
            status = .offline
        } else if status == .offline {
            status = .syncing
        }
    }

    // MARK: - Private

    private func apply(_ event: SyncEvent) {
        status = SyncStatusReducer.reduce(status, with: event)
    }

    private func readAccount() async {
        guard let account else { return }
        let state = await account.state()
        status = SyncStatusReducer.reduce(status, account: state)
    }
}
