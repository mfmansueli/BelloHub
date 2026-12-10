//
//  ConsentToReview.swift
//  BelloHub
//

import Foundation

/// A consent signed by link that she has not opened yet (D231), as the lists that wait for her keep it in memory: only
/// what a row needs, never the signature, the selfie or the initials, which stay sealed in the vault.
struct ConsentToReview: Identifiable, Hashable, Sendable {
    let id: UUID
    let clientID: UUID
    /// Her label for it (the link's or the consent's title); nil shows the kind's title.
    let label: String?
    let kind: ConsentKind
    /// When the signature was filed on this iPhone.
    let receivedAt: Date

    init(id: UUID, clientID: UUID, label: String?, kind: ConsentKind, receivedAt: Date) {
        self.id = id
        self.clientID = clientID
        self.label = label
        self.kind = kind
        self.receivedAt = receivedAt
    }

    init(_ consent: ConsentRecord) {
        self.init(
            id: consent.id, clientID: consent.clientID, label: consent.label, kind: consent.kind,
            receivedAt: consent.createdAt
        )
    }
}
