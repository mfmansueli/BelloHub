//
//  ReadOnlyVault.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData

/// A real store on disk that can be read and refuses every save, like a full iPhone.
struct ReadOnlyVault {
    let repository: SwiftDataClientRecordRepository
    private let directory: URL

    static func make(
        seed: (SwiftDataClientRecordRepository) async throws -> Void
    ) async throws -> ReadOnlyVault {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("vault-read-only-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let store = directory.appendingPathComponent("vault.store")
        let codec = VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256)))
        try await seed(SwiftDataClientRecordRepository(
            modelContainer: try VaultContainerFactory.make(storage: .file(store)), codec: codec,
            clock: { TestClock.now }
        ))
        let container = try ModelContainer(
            for: Schema(versionedSchema: CurrentVaultSchema.self),
            configurations: ModelConfiguration(url: store, allowsSave: false, cloudKitDatabase: .none)
        )
        return ReadOnlyVault(
            repository: SwiftDataClientRecordRepository(
                modelContainer: container, codec: codec, clock: { TestClock.now }
            ), directory: directory
        )
    }

    func remove() {
        try? FileManager.default.removeItem(at: directory)
    }
}
