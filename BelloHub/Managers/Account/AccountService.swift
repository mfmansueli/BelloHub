//
//  AccountService.swift
//  BelloHub
//

import Foundation
import Observation

/// Deleting her account (7.1), in the order the plan fixes: export first (the screen offers it), then the cascade.
/// The server is asked first so a failure there never leaves her with an empty iPhone and a live account; then the
/// vault is wiped, the seed leaves the Keychain, the local settings go, and the session ends. The vault is touched
/// **only** after `confirmed` was passed, which the screen sets from the explicit confirmation.
@MainActor
@Observable
final class AccountService {
    private(set) var isDeleting = false
    private(set) var errorMessage: String?
    /// The account was deleted and this iPhone wiped: the root ends the session and shows the done screen over
    /// Welcome, whatever happens to the sheet she started from. Cleared when she leaves that screen.
    private(set) var completedDeletion: AccountDeletionOutcome?

    private let vault: VaultService
    private let keyManager: KeyManager
    private let keyStore: any KeyStoring
    private let deleter: any AccountDeleting
    private let defaults: UserDefaults

    init(
        vault: VaultService,
        keyManager: KeyManager,
        keyStore: any KeyStoring,
        deleter: any AccountDeleting,
        defaults: UserDefaults = .standard
    ) {
        self.vault = vault
        self.keyManager = keyManager
        self.keyStore = keyStore
        self.deleter = deleter
        self.defaults = defaults
    }

    /// Runs the cascade. Returns nil, with `errorMessage` set, when the server refused or the vault could not be
    /// emptied; nothing local is touched before the server answered.
    func deleteAccount(_ request: AccountDeletionRequest, confirmed: Bool) async -> AccountDeletionOutcome? {
        guard confirmed, !isDeleting else { return nil }
        isDeleting = true
        errorMessage = nil
        defer { isDeleting = false }
        do {
            let outcome = try await serverOutcome(for: request)
            try await wipeDevice(.accountDeleted)
            defaults.set(request.userID, forKey: DefaultsKey.deletedAccountUserID)
            completedDeletion = outcome
            return outcome
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "account.delete.error",
                defaultValue: "We could not delete your account. Check your connection and try again."
            ))
            return nil
        }
    }

    func dismissError() {
        errorMessage = nil
    }

    /// How many confirmed online visits still to come deleting would cancel (ENTRY-04), for the offer step, and how
    /// many of her devices it erases (L3), for the confirmation. Nil when the server could not say (offline): the steps then
    /// say nothing rather than a wrong number.
    func deletionPreview() async -> AccountDeletionPreview? {
        try? await deleter.deletionPreview()
    }

    /// She read the done screen.
    func acknowledgeDeletion() {
        completedDeletion = nil
    }

    /// Erases the workspace another Apple ID left on this iPhone (D-B): the vault and the account's local settings go,
    /// her server account is not touched (the signed-in user is someone else). The seed stays in the Keychain: it is
    /// an iCloud Keychain item, and deleting it from here could remove the key of that professional's other iPhone
    /// (ASSUMPTION-3 in docs/agent-notes/flow-session.md). With iCloud sync on (D102) the deletions also reach the
    /// iCloud this iPhone is signed in to, as the confirmation says; the synced zone itself is not deleted
    /// (`VaultWipeScope.workspaceErased`). Throws when the vault could not be emptied.
    func eraseWorkspaceOnThisIPhone() async throws {
        try await wipeDevice(.workspaceErased)
    }

    /// Her account was deleted on another of her devices (L3): this iPhone drops what is left of it, as the deleting
    /// device did (`VaultWipeScope.accountDeleted`; the synced zone and the seed are already gone there). Throws when
    /// the vault could not be emptied.
    func eraseDeletedAccount() async throws {
        try await wipeDevice(.accountDeleted)
    }

    // MARK: - Private

    /// The server's answer, asked once per account: after it confirmed, the answer is kept until the wipe finished, so
    /// a second attempt never depends on a server account (and an Auth user) that no longer exist.
    private func serverOutcome(for request: AccountDeletionRequest) async throws -> AccountDeletionOutcome {
        if let stored = defaults.string(forKey: DefaultsKey.accountDeletionConfirmed),
           let outcome = AccountDeletionConfirmation.outcome(stored, userID: request.userID) {
            return outcome
        }
        let outcome = try await deleter.deleteAccount(request)
        defaults.set(
            AccountDeletionConfirmation.stored(outcome, userID: request.userID),
            forKey: DefaultsKey.accountDeletionConfirmed
        )
        return outcome
    }

    /// Deleting the account also removes the seed from her iCloud Keychain, so a copy CloudKit has not deleted yet
    /// (offline) cannot be opened by anyone.
    private func wipeDevice(_ scope: VaultWipeScope) async throws {
        guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
        try await repository.wipeEverything(scope)
        keyManager.lock()
        if scope == .accountDeleted { try keyStore.deleteSeed() }
        for key in DefaultsKey.clearedOnAccountDeletion {
            defaults.removeObject(forKey: key)
        }
        let prefixes = DefaultsKey.prefixesClearedOnAccountDeletion.map { $0 + "." }
        for key in defaults.dictionaryRepresentation().keys where prefixes.contains(where: key.hasPrefix) {
            defaults.removeObject(forKey: key)
        }
    }
}
