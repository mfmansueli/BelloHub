//
//  SharedValueList.swift
//  BelloHub
//

import Foundation
import os

/// One list of her small shared values (D210), kept in the vault key by key (`SharedEntry`) so every device has the
/// same: a send-queue decision taken on her iPhone is there on her other one. The owning service keeps the values in
/// memory as before and tells this list each change; the list writes it and hands back the whole list whenever the
/// vault changes (her other device's change arriving through iCloud). While her own writes are on their way, older
/// readings are not handed back, so a change never flickers back. Of two writes of one key, the later decision stays
/// (`SharedEntry.replaces`).
@MainActor
final class SharedValueList<Value: Codable & Sendable> {
    let namespace: String
    private let vault: VaultService
    private let now: @Sendable () -> Date
    private var watch: Task<Void, Never>?
    private var writing: Task<Void, Never>?
    private var pending = 0
    private var onChange: (([String: Value]) -> Void)?
    private static var logger: Logger { Logger(subsystem: "app.bellohub", category: "vault") }

    init(namespace: String, vault: VaultService, now: @escaping @Sendable () -> Date) {
        self.namespace = namespace
        self.vault = vault
        self.now = now
    }

    /// Reads the list and watches it: `onChange` gets the whole list now and after every change, her other device's
    /// included. The vault is the only copy (D216): nothing is kept on the device.
    func start(onChange: @escaping ([String: Value]) -> Void) {
        stop()
        self.onChange = onChange
        guard let repository = vault.repository else { return }
        let namespace = namespace
        watch = Task { [weak self] in
            for await entries in repository.sharedEntryChanges(namespace: namespace) {
                guard let self, !Task.isCancelled else { return }
                self.deliver(entries)
            }
        }
    }

    func stop() {
        watch?.cancel()
        watch = nil
        onChange = nil
    }

    /// Stores these keys; nil removes one (kept as a removal, so her other device learns it went).
    func set(_ values: [String: Value?]) {
        guard let repository = vault.repository, !values.isEmpty else { return }
        let moment = now()
        let entries = values.map { key, value in
            SharedEntry(namespace: namespace, key: key,
                        payload: value.flatMap { try? JSONEncoder().encode($0) } ?? Data(), updatedAt: moment)
        }
        enqueue { try await repository.save(entries) }
    }

    /// Forgets keys for good (expired): no removal is kept.
    func forget(_ keys: [String]) {
        guard let repository = vault.repository, !keys.isEmpty else { return }
        let ids = keys.map { SharedEntry.id(namespace: namespace, key: $0) }
        enqueue { try await repository.deleteSharedEntries(ids: ids) }
    }

    /// Reads the list again and hands it back (pull to refresh; iCloud's import already does it by itself).
    func reload() async {
        guard pending == 0, let repository = vault.repository,
              let entries = try? await repository.sharedEntries(namespace: namespace) else { return }
        deliver(entries)
    }

    /// The list as the vault holds it now, read once without watching (a screen that reads it when it opens); nil
    /// when the vault cannot be read.
    func values() async -> [String: Value]? {
        guard let repository = vault.repository,
              let entries = try? await repository.sharedEntries(namespace: namespace) else { return nil }
        return Self.decode(entries)
    }

    /// Waits for the writes asked so far (tests, and a screen that must read what it just wrote).
    func settle() async {
        await writing?.value
    }

    // MARK: - Private

    /// The write is asked at her tap: the app stays awake until it committed (`VaultWriteActivity`), so leaving the
    /// app right away never cuts it.
    private func enqueue(_ write: @escaping @Sendable () async throws -> Void) {
        pending += 1
        VaultWriteActivity.shared.begin()
        let previous = writing
        let namespace = namespace
        writing = Task { [weak self] in
            await previous?.value
            do {
                try await write()
            } catch {
                // Never silent (2026-12-07: a decision that did not reach the vault was offered again on the other
                // iPhone). No key or value is logged.
                let kind = String(describing: type(of: error))
                Self.logger.error("Shared list \(namespace, privacy: .public) not written: \(kind, privacy: .public)")
                Self.logger.debug("Shared list write error: \(String(describing: error), privacy: .private)")
            }
            await self?.finishWrite()
            VaultWriteActivity.shared.end()
        }
    }

    private func finishWrite() async {
        pending -= 1
        guard pending == 0, let repository = vault.repository,
              let entries = try? await repository.sharedEntries(namespace: namespace) else { return }
        deliver(entries)
    }

    private func deliver(_ entries: [SharedEntry]) {
        guard pending == 0 else { return }
        onChange?(Self.decode(entries))
    }

    private static func decode(_ entries: [SharedEntry]) -> [String: Value] {
        var values: [String: Value] = [:]
        for entry in entries where !entry.isRemoval {
            if let value = try? JSONDecoder().decode(Value.self, from: entry.payload) { values[entry.key] = value }
        }
        return values
    }
}
