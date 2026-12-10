//
//  AccountDeleting.swift
//  BelloHub
//

/// The server half of deleting her account: the `deleteAccount` function removes the account document, bookings and
/// mailbox, and revokes the Apple token with the fresh authorization code in the request (D44). The app calls it
/// through `RemoteAccountDeleter`; DEBUG launches without a server use `OfflineAccountDeleter` (`deviceOnly`). The
/// device half (vault, key, session) is `AccountService`'s and runs only after this answered without throwing.
protocol AccountDeleting: Sendable {
    func deleteAccount(_ request: AccountDeletionRequest) async throws -> AccountDeletionOutcome
    /// The confirmed online visits still to come that deleting would cancel, each client told by e-mail (ENTRY-04), and
    /// how many of her devices are signed in (L3): `previewAccountDeletion`. Read-only on the server.
    func deletionPreview() async throws -> AccountDeletionPreview
}
