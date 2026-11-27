//
//  InMemoryClientRecordRepository+Checkins.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension InMemoryClientRecordRepository {
    func checkins(for clientID: UUID) -> [ClientCheckin] {
        checkinsByID.values.filter { $0.clientID == clientID }
            .sorted { ($0.sentAt, $0.id.uuidString) > ($1.sentAt, $1.id.uuidString) }
    }

    func save(_ checkin: ClientCheckin) {
        guard !checkinsByID.values.contains(where: { $0.sourceID == checkin.sourceID && $0.id != checkin.id })
        else { return }
        checkinsByID[checkin.id] = checkin
        changes.notify()
    }
}
#endif
