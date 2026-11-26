//
//  BookingAttemptTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-07: a paused client's try, as the server writes it (docs/agent-notes/w5-jserver.md, SV-03).
@Suite("BookingAttempt")
struct BookingAttemptTests {
    private func attempt(_ id: String, lastAt: Date, tries: Int = 1) -> BookingAttempt {
        BookingAttempt(
            id: id, client: .init(name: "Ana Costa", phone: "+5511955550001"), cause: .noShows,
            serviceName: "Peeling", startsAt: TestClock.days(3), attempts: tries, firstAt: TestClock.days(-2),
            lastAt: lastAt
        )
    }

    @Test("The server's document decodes, an unknown cause reads as stopped and missing counts as one try")
    func decodes() throws {
        let json = """
        {"id":"a1","client":{"name":"Ana","phone":"+5511955550001"},"cause":"somethingNew","serviceName":"Peeling",
         "startsAt":"2026-10-04T12:00:00Z","lastAt":"2026-10-01T12:00:00Z","ownerUid":"u1","phoneHash":"x"}
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(BookingAttempt.self, from: Data(json.utf8))
        #expect(decoded.cause == .stopped && decoded.attempts == 1 && decoded.firstAt == decoded.lastAt)
    }

    @Test("A try she looked at leaves until the client tries again")
    func seenUntilTheNextTry() {
        var snapshot = InboxSnapshot()
        snapshot.attempts = [attempt("a1", lastAt: TestClock.days(-1))]
        #expect(snapshot.unseenAttempts.count == 1)
        #expect(AlertsBadge.count(snapshot: snapshot, refusedMoves: 0, conflicts: 0, now: TestClock.now) == 1)

        snapshot.seenUpdates[InboxSnapshot.attemptSeenKey("a1")] = TestClock.days(-1)
        #expect(snapshot.unseenAttempts.isEmpty)

        snapshot.attempts = [attempt("a1", lastAt: TestClock.now, tries: 2)]
        #expect(snapshot.unseenAttempts.map(\.attempts) == [2])
    }

    @Test("Each try is matched to her client by phone")
    func matchesTheClient() {
        let clientID = UUID()
        let alerts = BookingAttemptAlert.make(
            [attempt("a1", lastAt: TestClock.now)], clientIDs: ["+5511955550001": clientID]
        )
        #expect(alerts.first?.clientID == clientID)
    }
}
