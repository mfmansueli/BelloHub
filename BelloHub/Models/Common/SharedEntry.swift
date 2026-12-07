//
//  SharedEntry.swift
//  BelloHub
//

import Foundation

/// One small value of hers that every device must agree on (D210): a send-queue decision, the chat app she uses with
/// a client, a follow-up she put off, a visit she is closing. Kept in the vault, one item per key, so two devices that
/// change different keys never collide and the same key on two devices is one record (D205). An empty `payload` is
/// a removal, kept so a device that still has the value learns it went.
struct SharedEntry: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    /// Which list it belongs to (`sendQueue.decision`); in the clear, to read one list.
    let namespace: String
    let key: String
    var payload: Data
    var updatedAt: Date

    init(namespace: String, key: String, payload: Data, updatedAt: Date) {
        self.id = Self.id(namespace: namespace, key: key)
        self.namespace = namespace
        self.key = key
        self.payload = payload
        self.updatedAt = updatedAt
    }

    var isRemoval: Bool { payload.isEmpty }

    /// A value a device kept before D210, carried into the vault dated a century back (`VaultDuplicates`): it never
    /// replaces a value already there, from this device or another.
    var isCarriedOver: Bool { updatedAt < Date(timeIntervalSince1970: 0) }

    /// Whether storing `self` over `stored` keeps the later decision: an older write that arrives late never wins.
    func replaces(_ stored: SharedEntry?) -> Bool {
        guard let stored else { return true }
        return !isCarriedOver && updatedAt >= stored.updatedAt
    }

    static func id(namespace: String, key: String) -> UUID {
        StableUUID.make("bellohub.shared.\(namespace).\(key)")
    }
}
