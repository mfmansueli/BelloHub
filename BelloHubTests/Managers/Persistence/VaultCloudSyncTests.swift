//
//  VaultCloudSyncTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreData
import CryptoKit
import Foundation
import SwiftData
import Testing

/// The vault as it syncs with iCloud (D102): what CloudKit is allowed to read, that the option needs no migration,
/// and what each wipe does to the iCloud copy (with a fake CloudKit zone eraser; the real sync is the two-iPhone check,
/// docs/14 H3).
@MainActor
@Suite("Vault iCloud sync", .serialized)
struct VaultCloudSyncTests {
    /// The vault schema before `.allowsCloudEncryption`: the same columns, the same version.
    enum PreEncryptionVaultSchema: VersionedSchema {
        static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
        static var models: [any PersistentModel.Type] { [VaultItem.self] }

        @Model
        final class VaultItem {
            var id: UUID = UUID()
            var kindRaw: String = ""
            var ownerID: UUID?
            var secondaryID: UUID?
            var dateA: Date?
            var dateB: Date?
            var textKey: String?
            var statusRaw: String?
            var plain: Data = Data()
            var sealed: Data?
            var thumbnail: Data?
            @Attribute(.externalStorage) var blob: Data?
            var createdAt: Date = Date(timeIntervalSince1970: 0)
            var updatedAt: Date = Date(timeIntervalSince1970: 0)

            init(id: UUID, kindRaw: String) {
                self.id = id
                self.kindRaw = kindRaw
            }
        }
    }

    private func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("vault-cloud-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    // MARK: - What CloudKit can read

    @Test("Every column but the app-sealed photo asset is a CloudKit encrypted value")
    func columnsAreEncryptedInCloudKit() throws {
        let model = try #require(NSManagedObjectModel.makeManagedObjectModel(for: [VaultItem.self]))
        let attributes = try #require(model.entitiesByName["VaultItem"]).attributesByName

        for (name, attribute) in attributes where name != "blob" {
            #expect(attribute.allowsCloudEncryption, "\(name) would reach CloudKit readable by Apple")
        }
        #expect(attributes["blob"]?.allowsExternalBinaryDataStorage == true, "the photo bytes stay an asset")
    }

    @Test("The encryption option keeps the version hash, so a store written before it opens with no migration")
    func encryptionOptionNeedsNoMigration() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = directory.appendingPathComponent("vault.store")
        let id = UUID()
        do {
            let before = try ModelContainer(for: Schema(versionedSchema: PreEncryptionVaultSchema.self),
                                            configurations: ModelConfiguration(url: store, cloudKitDatabase: .none))
            let context = ModelContext(before)
            let row = PreEncryptionVaultSchema.VaultItem(id: id, kindRaw: VaultKind.client.rawValue)
            row.textKey = "Ana Costa"
            context.insert(row)
            try context.save()
        }

        let current = try VaultContainerFactory.make(storage: .file(store))
        let rows = try ModelContext(current).fetch(FetchDescriptor<VaultItem>())

        #expect(rows.map(\.id) == [id])
        #expect(rows.first?.textKey == "Ana Costa")
    }

    @Test("A store built with the container syncs with it; one built without stays on this iPhone")
    func syncFlag() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let codec = VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256)))
        let synced = SwiftDataClientRecordRepository(
            modelContainer: try VaultContainerFactory.make(
                storage: .file(directory.appendingPathComponent("synced.store")),
                cloudKitContainerID: VaultCloud.containerID
            ),
            codec: codec
        )
        let local = SwiftDataClientRecordRepository(
            modelContainer: try VaultContainerFactory.make(storage: .file(directory.appendingPathComponent("l.store"))),
            codec: codec
        )

        #expect(synced.cloudKitContainerID == VaultCloud.containerID)
        #expect(VaultService(repository: synced).syncsWithICloud)
        #expect(!VaultService(repository: local).syncsWithICloud)
        #expect(!VaultService(repository: InMemoryClientRecordRepository()).syncsWithICloud)
    }

    // MARK: - Wipes and the iCloud copy

    private struct Rig {
        let directory: URL
        let repository: SwiftDataClientRecordRepository
        let eraser: FakeZoneEraser
        let service: AccountService
        let keyStore: InMemoryKeyStore
        let defaults: UserDefaults
        let suite: String

        func remove() {
            defaults.removePersistentDomain(forName: suite)
            try? FileManager.default.removeItem(at: directory)
        }
    }

    private func makeRig(syncs: Bool = true, eraserFails: Bool = false) async throws -> Rig {
        let directory = try makeDirectory()
        let container = try VaultContainerFactory.make(
            storage: .file(directory.appendingPathComponent("vault.store")),
            cloudKitContainerID: syncs ? VaultCloud.containerID : nil
        )
        let eraser = FakeZoneEraser(fails: eraserFails)
        let repository = SwiftDataClientRecordRepository(
            modelContainer: container, codec: VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256))),
            zoneEraser: eraser
        )
        _ = try await repository.save(makeClient(name: "Ana Costa"))
        let suite = "vault-cloud-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let keyStore = InMemoryKeyStore()
        let keyManager = KeyManager(store: keyStore)
        try keyManager.prepare(createIfMissing: true)
        let service = AccountService(
            vault: VaultService(repository: repository), keyManager: keyManager, keyStore: keyStore,
            deleter: FakeAccountDeleter(outcome: .deleted), defaults: defaults
        )
        return Rig(directory: directory, repository: repository, eraser: eraser, service: service, keyStore: keyStore,
                   defaults: defaults, suite: suite)
    }

    @Test("Deleting her account empties the vault, deletes the synced zone and the seed in her iCloud Keychain")
    func accountDeletionRemovesTheICloudCopy() async throws {
        let rig = try await makeRig()
        defer { rig.remove() }

        let outcome = await rig.service.deleteAccount(AccountDeletionRequest(userID: "u1"), confirmed: true)

        #expect(outcome == .deleted)
        #expect(try await rig.repository.allClients().isEmpty)
        #expect(rig.eraser.erasedContainers == [VaultCloud.containerID])
        #expect(try rig.keyStore.loadSeed() == nil)
    }

    @Test("Offline, the zone deletion fails quietly: the account is still deleted and the vault emptied")
    func zoneDeletionIsBestEffort() async throws {
        let rig = try await makeRig(eraserFails: true)
        defer { rig.remove() }

        let outcome = await rig.service.deleteAccount(AccountDeletionRequest(userID: "u1"), confirmed: true)

        #expect(outcome == .deleted)
        #expect(rig.service.errorMessage == nil)
        #expect(try await rig.repository.allClients().isEmpty)
        #expect(rig.eraser.erasedContainers.count == 1)
    }

    @Test("Erasing another Apple ID's workspace deletes the items only: the synced zone and the seed stay")
    func workspaceEraseLeavesTheZone() async throws {
        let rig = try await makeRig()
        defer { rig.remove() }

        try await rig.service.eraseWorkspaceOnThisIPhone()

        #expect(try await rig.repository.allClients().isEmpty)
        #expect(rig.eraser.erasedContainers.isEmpty)
        #expect(try rig.keyStore.loadSeed() != nil)
    }

    @Test("A vault that does not sync never asks CloudKit to delete anything")
    func localVaultTouchesNoZone() async throws {
        let rig = try await makeRig(syncs: false)
        defer { rig.remove() }

        _ = await rig.service.deleteAccount(AccountDeletionRequest(userID: "u1"), confirmed: true)

        #expect(try await rig.repository.allClients().isEmpty)
        #expect(rig.eraser.erasedContainers.isEmpty)
    }
}
