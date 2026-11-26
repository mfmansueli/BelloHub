//
//  SwiftDataClientRecordRepository+Checkins.swift
//  BelloHub
//

import Foundation

extension SwiftDataClientRecordRepository {
    func checkins(for clientID: UUID) throws -> [ClientCheckin] {
        try values(ClientCheckin.self, from: items(kind: .checkin, ownerID: clientID))
            .sorted { ($0.sentAt, $0.id.uuidString) > ($1.sentAt, $1.id.uuidString) }
    }

    func save(_ checkin: ClientCheckin) throws {
        let kept = try values(ClientCheckin.self, from: items(kind: .checkin, ownerID: checkin.clientID))
        guard !kept.contains(where: { $0.sourceID == checkin.sourceID && $0.id != checkin.id }) else { return }
        try upsert(checkin)
        try commit()
    }
}
