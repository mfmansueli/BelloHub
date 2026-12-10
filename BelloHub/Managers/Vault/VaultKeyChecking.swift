//
//  VaultKeyChecking.swift
//  BelloHub
//

/// Whether the key in memory opens the records already in her vault. The app lock asks it before it opens the app, so
/// an iPhone whose key is not the one her records were sealed with (a key made here before the right one arrived with
/// iCloud Keychain) shows the Locked screen's key options instead of an app where every client "cannot be read".
@MainActor
protocol VaultKeyChecking: AnyObject {
    /// False only when the vault holds clients and the key opens none of them, and she has not chosen to go on with
    /// this key. An empty vault, or a store that is not open, answers true: neither is a key problem.
    func keyOpensVault() async -> Bool

    /// "Continue without them" (D201): remembers the key in memory as hers. From now on the records it cannot open are
    /// left out of her lists, sealed and kept, and this key is not asked about again. Call with the keys in memory.
    func acceptCurrentKey()
}
