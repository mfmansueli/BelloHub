//
//  RecentClientsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RecentClients")
struct RecentClientsTests {
    private func makeAddedClient(_ name: String, daysAgo: Int, archived: Bool = false) -> Client {
        Client(name: name, isArchived: archived, createdAt: TestClock.days(-daysAgo))
    }

    @Test("The clients seen last come first, each once, and future or cancelled visits do not count")
    func lastSeenFirst() {
        let ana = makeAddedClient("Ana", daysAgo: 300)
        let bia = makeAddedClient("Bia", daysAgo: 300)
        let cris = makeAddedClient("Cris", daysAgo: 300)
        let visits = [
            makeVisit(clientID: ana.id, start: TestClock.days(-10)),
            makeVisit(clientID: bia.id, start: TestClock.days(-2)),
            makeVisit(clientID: ana.id, start: TestClock.days(-1)),
            makeVisit(clientID: cris.id, start: TestClock.days(2)),
            makeVisit(clientID: cris.id, start: TestClock.days(-3), status: .cancelled)
        ]

        let picked = RecentClients.pick(clients: [ana, bia, cris], appointments: visits, now: TestClock.now, limit: 2)

        #expect(picked.map(\.name) == ["Ana", "Bia"])
    }

    @Test("With few visits, the clients added last fill the shortcuts; archived ones never show")
    func fillsWithNewest() {
        let old = makeAddedClient("Old", daysAgo: 90)
        let new = makeAddedClient("New", daysAgo: 1)
        let gone = makeAddedClient("Gone", daysAgo: 0, archived: true)
        let seen = makeAddedClient("Seen", daysAgo: 200)
        let visits = [makeVisit(clientID: seen.id, start: TestClock.days(-5))]

        let picked = RecentClients.pick(clients: [old, new, gone, seen], appointments: visits, now: TestClock.now)

        #expect(picked.map(\.name) == ["Seen", "New", "Old"])
    }
}
