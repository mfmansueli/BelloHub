//
//  ClientHistoryRotorEntriesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientHistoryRotorEntries")
struct ClientHistoryRotorEntriesTests {
    private let client = UUID()
    private let formatters = Formatters(
        locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "BRL", firstWeekday: 2
    )

    private func timeline(_ input: ClientTimelineBuilder.Input) -> ClientTimeline {
        ClientTimelineBuilder.make(input, now: TestClock.now, list: { $0.joined(separator: ", ") })
    }

    @Test("History goes line to line as shown: the last visit on top, then every other line, newest first")
    func order() throws {
        let record = makeRecord(clientID: client, serviceName: "Deep Cleansing", createdAt: TestClock.days(-10))
        let pending = makeAppointment(clientID: client, daysFromNow: -2, serviceName: "Peel")
        let cancelled = makeAppointment(
            clientID: client, daysFromNow: -5, status: .cancelled, serviceName: "Brows", cancelledBy: .client
        )
        let result = timeline(.init(records: [record], appointments: [pending, cancelled]))
        let lines = ClientHistoryRotorEntries.lines(result, formatters: formatters, now: TestClock.now)
        let lastID = ClientTimelineEntry.visit(try #require(result.lastVisit)).id
        #expect(lines.map(\.id) == [lastID] + result.linesAfterLastVisit.map(\.id))
        #expect(lines.count == 3)
        #expect(lines[0].label.contains("Deep Cleansing"))
        #expect(lines[1].label.hasSuffix("Peel, Record pending"))
        #expect(lines[2].label.hasSuffix("Brows, Canceled booking"))
    }

    @Test("A stop never reads the middle dot or an isolate mark; an empty history has no stop")
    func clean() {
        let record = makeRecord(clientID: client, serviceName: "Glow \u{2068}·\u{2069} Facial")
        let lines = ClientHistoryRotorEntries.lines(
            timeline(.init(records: [record])), formatters: formatters, now: TestClock.now
        )
        #expect(lines.allSatisfy { !$0.label.contains("·") })
        #expect(lines.allSatisfy { !$0.label.unicodeScalars.contains { (0x2066...0x2069).contains($0.value) } })
        #expect(ClientHistoryRotorEntries.lines(.empty, formatters: formatters, now: TestClock.now).isEmpty)
    }
}
