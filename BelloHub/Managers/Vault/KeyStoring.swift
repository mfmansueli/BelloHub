//
//  KeyStoring.swift
//  BelloHub
//

import Foundation

/// Where the 128-bit seed lives between launches (iCloud Keychain in the app, memory in tests), with the number of the
/// inbox key generation in use. Nothing else reads or writes the seed.
protocol KeyStoring: Sendable {
    /// The seed, or nil when this device has none (a fresh install, or iCloud Keychain is off).
    func loadSeed() throws -> Data?
    func saveSeed(_ seed: Data) throws
    /// Removes the seed and the inbox generation that belongs to it.
    func deleteSeed() throws
    /// The inbox key generation her booking page uses (docs/06 section 4.3), kept next to the seed so it reaches a new
    /// iPhone the same way; nil until she replaces her form key for the first time.
    func loadInboxGeneration() throws -> Int?
    func saveInboxGeneration(_ generation: Int) throws
}
