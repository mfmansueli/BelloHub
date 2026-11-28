//
//  RecentClients.swift
//  BelloHub
//

import Foundation

/// The clients New appointment offers as one-tap shortcuts before one is chosen (D110): the ones she saw last, most
/// recent first, then the ones she added last, so a new professional's first clients show up too. Archived clients
/// and cancelled visits do not count. Pure.
enum RecentClients {
    static let limit = 3

    static func pick(clients: [Client], appointments: [Appointment], now: Date, limit: Int = limit) -> [Client] {
        let active = clients.filter { !$0.isArchived }
        let byID = Dictionary(active.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var picked: [Client] = []
        var seen: Set<UUID> = []
        let visits = appointments
            .filter { $0.startsAt <= now && $0.status != .cancelled }
            .sorted { $0.startsAt > $1.startsAt }
        for visit in visits {
            guard picked.count < limit else { break }
            guard let client = byID[visit.clientID], seen.insert(client.id).inserted else { continue }
            picked.append(client)
        }
        for client in active.sorted(by: { $0.createdAt > $1.createdAt }) {
            guard picked.count < limit else { break }
            if seen.insert(client.id).inserted { picked.append(client) }
        }
        return picked
    }
}
