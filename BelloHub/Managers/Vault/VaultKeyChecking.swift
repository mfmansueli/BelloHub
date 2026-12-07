//
//  VaultKeyChecking.swift
//  BelloHub
//

/// Whether the key in memory opens the records already in her vault. The app lock asks it before it opens the app, so
/// an iPhone whose key is not the one her records were sealed with (a key made here before the right one arrived with
/// iCloud Keychain) shows the Locked screen's key options instead of an app where every client "cannot be read".
@MainActor
protocol VaultKeyChecking: AnyObject {
    /// False only when the vault holds clients and the key opens none of them. An empty vault, or a store that is not
    /// open, answers true: neither is a key problem.
    func keyOpensVault() async -> Bool
}
