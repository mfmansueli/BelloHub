//
//  FormSendRecents.swift
//  BelloHub
//

import Foundation

/// The clients she saw last, for the top of the list when she chooses who a form is for.
enum FormSendRecents {
    struct Entry: Equatable, Sendable {
        let clientID: UUID
        let lastVisit: Date
    }

    static let limit = 5

    /// Each client once, the latest visit first. Visits still ahead, cancelled or missed do not count.
    static func entries(_ appointments: [Appointment], now: Date) -> [Entry] {
        var latest: [UUID: Date] = [:]
        for visit in appointments where visit.startsAt <= now && visit.status != .cancelled && visit.status != .noShow {
            latest[visit.clientID] = max(latest[visit.clientID] ?? .distantPast, visit.startsAt)
        }
        return latest.map { Entry(clientID: $0.key, lastVisit: $0.value) }
            .sorted { ($0.lastVisit, $0.clientID.uuidString) > ($1.lastVisit, $1.clientID.uuidString) }
            .prefix(limit).map(\.self)
    }
}
