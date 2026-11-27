//
//  ICloudAccountState.swift
//  BelloHub
//

/// This iPhone's iCloud account, as far as the vault's sync is concerned (CloudKit's `CKAccountStatus`, kept out of
/// the models).
enum ICloudAccountState: Equatable, Sendable {
    case available
    /// Not signed in to iCloud, or iCloud turned off for Bello Hub.
    case noAccount
    /// Screen Time or a device profile does not allow iCloud.
    case restricted
    /// Signed in, but iCloud needs her password again (Settings shows it at the top).
    case temporarilyUnavailable
    /// CloudKit could not tell (no answer yet); the status is left as it is.
    case unknown
}
