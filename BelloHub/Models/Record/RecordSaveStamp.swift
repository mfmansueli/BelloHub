//
//  RecordSaveStamp.swift
//  BelloHub
//

import Foundation

/// Which save of a treatment record this is, and which device made it (D209). The repository stamps every save; an
/// editor sends back the stamp it loaded, so a save that would replace a version another device stored in the
/// meantime is seen (`RecordConflictRules`). Bookkeeping, not what the record says: two records that say the same
/// are equal whatever their stamps.
struct RecordSaveStamp: Hashable, Codable, Sendable {
    var revision: UUID?
    /// This install's id (`VaultDevice`).
    var device: String?

    static func == (_: RecordSaveStamp, _: RecordSaveStamp) -> Bool { true }

    func hash(into hasher: inout Hasher) {}

    var isEmpty: Bool { revision == nil && device == nil }
}
