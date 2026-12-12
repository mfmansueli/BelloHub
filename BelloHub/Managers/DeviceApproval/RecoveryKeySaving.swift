//
//  RecoveryKeySaving.swift
//  BelloHub
//

/// The system's password save for the recovery key (K12): the iOS sheet asks her, Passwords keeps it. A protocol so
/// tests and UI tests never show the sheet.
protocol RecoveryKeySaving: Sendable {
    /// Saves `password` for `account` on the AutoFill host. Throws when she declined or the system could not.
    func save(password: String, account: String) async throws
    /// Removes the saved key (account deletion, security checklist 8); the system asks her first.
    func remove(account: String) async throws
}
