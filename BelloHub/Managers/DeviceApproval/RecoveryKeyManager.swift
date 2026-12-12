//
//  RecoveryKeyManager.swift
//  BelloHub
//

import Foundation
import Observation

/// The optional recovery key (D340, D341, D344): her vault seed itself, saved as a password in Apple's Passwords for
/// the AutoFill host and read back only through AutoFill. The app never keeps it, never logs it and never puts it on
/// the pasteboard; it only remembers that and when she saved it, and whether the one offer was answered.
@MainActor
@Observable
final class RecoveryKeyManager {
    /// The host that serves only the apple-app-site-association file (security checklist 9, D349): no page, no form,
    /// so no booking page can ever be offered her key by AutoFill.
    nonisolated static let host = "keys.bellohub.app"

    /// When she saved it on this account (nil: never, as far as this iPhone knows).
    private(set) var savedAt: Date?
    /// The user name of the key saved from this install, kept in memory past the account deletion's wipe of her
    /// defaults, so the last screen can still offer to remove it (checklist 8).
    private(set) var savedAccount: String?
    private(set) var isSaving = false

    @ObservationIgnored private let saver: any RecoveryKeySaving
    @ObservationIgnored private let keys: KeyManager
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var userID: String?

    init(
        saver: any RecoveryKeySaving = SharedWebCredentialSaver(), keys: KeyManager, defaults: UserDefaults = .standard,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.saver = saver
        self.keys = keys
        self.defaults = defaults
        self.now = now
    }

    // MARK: - Session

    func startListening(userId: String) {
        userID = userId
        savedAt = defaults.object(forKey: key(DefaultsKey.recoveryKeySavedAt)) as? Date
        savedAccount = defaults.string(forKey: key(DefaultsKey.recoveryKeyAccount)) ?? savedAccount
    }

    func stopListening() {
        userID = nil
        savedAt = nil
    }

    // MARK: - The offer (K11, D344)

    /// Offered once, at the end of the setup; "Not now" never asks again.
    var shouldOffer: Bool {
        userID != nil && savedAt == nil && !defaults.bool(forKey: key(DefaultsKey.recoveryKeyOfferAnswered))
    }

    func answerOffer() {
        defaults.set(true, forKey: key(DefaultsKey.recoveryKeyOfferAnswered))
    }

    // MARK: - Save (K12, K13)

    /// Shows iOS's "Save password?" sheet with her key. True when it was saved. The text exists only for the call.
    func save(accountName: String) async -> Bool {
        guard !isSaving, let seed = try? keys.currentSeed() else { return false }
        isSaving = true
        defer { isSaving = false }
        do {
            try await saver.save(password: RecoveryKeyCode.encode(seed), account: accountName)
        } catch {
            return false
        }
        let date = now()
        savedAt = date
        defaults.set(date, forKey: key(DefaultsKey.recoveryKeySavedAt))
        defaults.set(accountName, forKey: key(DefaultsKey.recoveryKeyAccount))
        savedAccount = accountName
        answerOffer()
        return true
    }

    /// Account deletion (security checklist 8): asks the system to remove the saved key. False when it could not
    /// (she declined, or it was never saved here): the last screen then tells her to delete it in Passwords.
    func removeSavedKey() async -> Bool {
        guard let account = savedAccount else { return false }
        do {
            try await saver.remove(account: account)
            savedAccount = nil
            return true
        } catch {
            return false
        }
    }

    private func key(_ base: String) -> String { base + "." + (userID ?? "") }
}
