//
//  VaultContainerFactory.swift
//  BelloHub
//

import Foundation
import SwiftData

/// Builds the `ModelContainer` of the vault. Everything about where and how it is stored is decided here.
enum VaultContainerFactory {
    enum Storage: Equatable, Sendable {
        case inMemory
        case file(URL)
        /// The default store location of the app.
        case standard
    }

    /// Every file of a store on this iPhone: the store, its journal, and the folder beside it that holds external data
    /// and the mirroring's own files. Empty for a store in memory.
    static func localFiles(storage: Storage) -> [URL] {
        let url: URL
        switch storage {
        case .inMemory: return []
        case .file(let file): url = file
        case .standard: url = ModelConfiguration(cloudKitDatabase: .none).url
        }
        let folder = url.deletingLastPathComponent()
        let name = url.deletingPathExtension().lastPathComponent
        return [
            url, URL(fileURLWithPath: url.path + "-shm"), URL(fileURLWithPath: url.path + "-wal"),
            folder.appendingPathComponent(".\(name)_SUPPORT", isDirectory: true),
            folder.appendingPathComponent("\(name)_ckAssets", isDirectory: true)
        ]
    }

    /// - Parameters:
    ///   - cloudKitContainerID: `VaultCloud.containerID` syncs through the professional's private CloudKit database
    ///     (what the app does, D102). Nil keeps the vault on this phone only (tests, and the fallback of
    ///     `VaultService.live`). Never left to SwiftData's `.automatic`, which turns mirroring on by itself.
    static func make(storage: Storage, cloudKitContainerID: String? = nil) throws -> ModelContainer {
        let cloudKit: ModelConfiguration.CloudKitDatabase = cloudKitContainerID.map { .private($0) } ?? .none
        let configuration: ModelConfiguration
        switch storage {
        case .inMemory:
            configuration = ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        case .file(let url):
            configuration = ModelConfiguration(url: url, cloudKitDatabase: cloudKit)
        case .standard:
            configuration = ModelConfiguration(cloudKitDatabase: cloudKit)
        }
        let container = try ModelContainer(
            for: Schema(versionedSchema: CurrentVaultSchema.self),
            migrationPlan: VaultMigrationPlan.self,
            configurations: configuration
        )
        if storage != .inMemory {
            // docs/06 section 4.4: the protection class is chosen here, not left to the default.
            VaultFileProtection.apply(to: configuration.url)
        }
        return container
    }
}
