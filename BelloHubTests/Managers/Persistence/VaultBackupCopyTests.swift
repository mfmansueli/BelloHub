//
//  VaultBackupCopyTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// The iPhone backup copies the vault's files and iCloud Keychain brings the key: the copy opens with everything in it,
/// and with another key nothing of the client can be read (M2).
@Suite("Vault in a backup")
struct VaultBackupCopyTests {
    private let key = SymmetricKey(size: .bits256)
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func repository(in directory: URL, key: SymmetricKey) throws -> SwiftDataClientRecordRepository {
        SwiftDataClientRecordRepository(
            modelContainer: try VaultContainerFactory.make(
                storage: .file(directory.appendingPathComponent("vault.store"))
            ),
            codec: VaultFieldCodec(keys: FixedKeyProvider(key: key))
        )
    }

    /// A vault filled on one iPhone, copied as a backup does.
    private func backup(of vault: FilledVault, in root: URL) async throws -> URL {
        let original = root.appendingPathComponent("original")
        let copy = root.appendingPathComponent("restored")
        try FileManager.default.createDirectory(at: original, withIntermediateDirectories: true)
        let filled = try repository(in: original, key: key)
        try await vault.save(in: filled)
        try FileManager.default.copyItem(at: original, to: copy)
        return copy
    }

    private func makeRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("vault-backup-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    @Test("A restored copy has her fields, what she remembers, her forms, drafts, links and answers")
    func restores() async throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let vault = FilledVault(at: now)
        let copy = try await backup(of: vault, in: root)

        let restored = try repository(in: copy, key: key)

        try await vault.expectWhole(in: restored)
    }

    @Test("Without her key the copy never shows what she remembers")
    func sealed() async throws {
        let root = try makeRoot()
        defer { try? FileManager.default.removeItem(at: root) }
        let vault = FilledVault(at: now)
        let copy = try await backup(of: vault, in: root)

        let files = try FileManager.default.contentsOfDirectory(at: copy, includingPropertiesForKeys: nil)
        let bytes = try files.filter { !$0.hasDirectoryPath }
            .reduce(into: Data()) { $0.append(try Data(contentsOf: $1)) }

        #expect(!bytes.isEmpty)
        for words in ["mild stinging", "Prefers silence", "reacts to heat", "Asked about sun"] {
            #expect(bytes.range(of: Data(words.utf8)) == nil, "\(words) is readable in the copy")
        }
    }
}
