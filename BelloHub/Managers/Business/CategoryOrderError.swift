//
//  CategoryOrderError.swift
//  BelloHub
//

/// Why the order of her categories could not be stored.
enum CategoryOrderError: Error {
    /// The profile is not loaded (the vault is locked): there is nothing to write the order on.
    case noProfile
}
