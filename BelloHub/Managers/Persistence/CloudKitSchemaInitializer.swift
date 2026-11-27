//
//  CloudKitSchemaInitializer.swift
//  BelloHub
//

#if DEBUG
import CoreData
import Foundation
import os
import SwiftData

/// `-initCloudKitSchema` (Debug builds only, docs/14 H2): writes the vault's whole CloudKit schema to the
/// **Development** environment, every field included, so the owner can deploy it to Production. The mirroring alone
/// creates a field only when a record carries a value for it, and a field missing in Production makes every later
/// export of that field fail on TestFlight and App Store builds. This is Apple's documented way for SwiftData: an
/// `NSPersistentCloudKitContainer` on the same model and container, on a throwaway store.
enum CloudKitSchemaInitializer {
    static func run(containerID: String = VaultCloud.containerID) {
        Task.detached(priority: .utility) {
            let logger = Logger(subsystem: "app.bellohub", category: "vault")
            guard let model = NSManagedObjectModel.makeManagedObjectModel(for: [VaultItem.self]) else { return }
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("cloudkit-schema.store")
            let description = NSPersistentStoreDescription(url: url)
            let options = NSPersistentCloudKitContainerOptions(containerIdentifier: containerID)
            description.cloudKitContainerOptions = options
            description.shouldAddStoreAsynchronously = false
            let container = NSPersistentCloudKitContainer(name: "CloudKitSchema", managedObjectModel: model)
            container.persistentStoreDescriptions = [description]
            container.loadPersistentStores { _, error in
                if let error { logger.error("schema store: \(error.localizedDescription, privacy: .public)") }
            }
            do {
                try container.initializeCloudKitSchema()
                logger.notice("CloudKit schema written to Development")
            } catch {
                logger.error("CloudKit schema not written: \(error.localizedDescription, privacy: .public)")
            }
            for store in container.persistentStoreCoordinator.persistentStores {
                try? container.persistentStoreCoordinator.remove(store)
            }
            try? FileManager.default.removeItem(at: url)
        }
    }
}
#endif
