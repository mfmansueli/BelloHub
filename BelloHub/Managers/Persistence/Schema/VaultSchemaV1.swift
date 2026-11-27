//
//  VaultSchemaV1.swift
//  BelloHub
//

import Foundation
import SwiftData

/// Version 1 of the vault schema: **one** table. Every kind of record is a `VaultItem` told apart by `kindRaw`, with
/// a few clear columns to query by, the non-sensitive JSON, and the sealed sensitive part. Why one table:
/// - The CloudKit schema only grows in production. A new kind of record is a new `kindRaw`, not a new record type,
///   so adding features never changes the CloudKit schema.
/// - Every attribute has a default or is optional, there is no unique constraint and no relationship, which is
///   everything CloudKit sync requires. Relations are ids, and the repository cascades deletes itself.
/// The trade-off, recorded in `docs/spikes/SPIKE-swiftdata-cloudkit.md`: a conflict between two devices editing the
/// same record is resolved for the whole record (last writer wins), not field by field.
///
/// D102, iCloud sync on: every column but `blob` is `.allowsCloudEncryption`, so CloudKit keeps it in the
/// record's encrypted values, end-to-end encrypted with keys in her iCloud Keychain. The sensitive part (`sealed`,
/// the thumbnail, the photo bytes) is sealed by the app before it reaches the store as well (D26), so the clear
/// columns (a client's name in `textKey`, a visit's date, the `plain` JSON) are what this option protects on its
/// own. `blob` is a CloudKit asset, already sealed by the app. The option leaves the Core Data version hash
/// unchanged, so stores written before it open with no migration stage
/// (`VaultCloudSyncTests.encryptionOptionNeedsNoMigration`); a CloudKit field cannot change its encryption once the
/// schema is in Production, so this is set before the first deploy (docs/14 H2).
enum VaultSchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] { [VaultItem.self] }

    @Model
    final class VaultItem {
        @Attribute(.allowsCloudEncryption) var id: UUID = UUID()
        @Attribute(.allowsCloudEncryption) var kindRaw: String = ""
        @Attribute(.allowsCloudEncryption) var ownerID: UUID?
        @Attribute(.allowsCloudEncryption) var secondaryID: UUID?
        @Attribute(.allowsCloudEncryption) var dateA: Date?
        @Attribute(.allowsCloudEncryption) var dateB: Date?
        @Attribute(.allowsCloudEncryption) var textKey: String?
        @Attribute(.allowsCloudEncryption) var statusRaw: String?
        /// The record as JSON with the sensitive properties removed.
        @Attribute(.allowsCloudEncryption) var plain: Data = Data()
        /// The sensitive properties, sealed with AES-GCM (nil when the record has none).
        @Attribute(.allowsCloudEncryption) var sealed: Data?
        /// A small sealed image for grids.
        @Attribute(.allowsCloudEncryption) var thumbnail: Data?
        /// Sealed photo bytes, kept as a file outside the database.
        @Attribute(.externalStorage) var blob: Data?
        @Attribute(.allowsCloudEncryption) var createdAt: Date = Date(timeIntervalSince1970: 0)
        @Attribute(.allowsCloudEncryption) var updatedAt: Date = Date(timeIntervalSince1970: 0)

        init(id: UUID, kindRaw: String, createdAt: Date, updatedAt: Date) {
            self.id = id
            self.kindRaw = kindRaw
            self.createdAt = createdAt
            self.updatedAt = updatedAt
        }
    }
}

/// The version the app runs on. A future version replaces this alias and adds a stage to `VaultMigrationPlan`.
typealias VaultItem = VaultSchemaV1.VaultItem
typealias CurrentVaultSchema = VaultSchemaV1
