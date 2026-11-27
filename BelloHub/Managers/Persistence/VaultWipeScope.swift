//
//  VaultWipeScope.swift
//  BelloHub
//

/// Why the vault is emptied, which decides what happens to the copy in iCloud (D102). Both scopes delete every item
/// one by one, and CloudKit mirroring sends every one of those deletions to the iCloud account this iPhone is signed in
/// to: a local-only erase cannot exist while the store syncs (the next import would bring every record back).
enum VaultWipeScope: Equatable, Sendable {
    /// Her account was deleted (7.1): the synced zone in her private database is deleted as well, so records this
    /// iPhone never downloaded go too and nothing waits on the deletions being sent.
    case accountDeleted
    /// Another Apple ID's workspace erased from this iPhone (D-B): only the item deletions, mirrored to the iCloud this
    /// iPhone syncs with. The zone itself is left alone, and the confirmation says the iCloud copy goes
    /// (`otherWorkspace.erase.confirmMessage`).
    case workspaceErased
}
