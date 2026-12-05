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

    private func items(_ input: ClientTimelineBuilder.Input) -> [RecordTimelineItem] {
        RecordTimelineBuilder.items(.init(timeline: timeline(input)))
    }

    @Test("History goes line to line as shown: every line, newest first")
    func order() {
        let record = makeRecord(clientID: client, serviceName: "Deep Cleansing", createdAt: TestClock.days(-10))
        let pending = makeAppointment(clientID: client, daysFromNow: -2, serviceName: "Peel")
        let cancelled = makeAppointment(
            clientID: client, daysFromNow: -5, status: .cancelled, serviceName: "Brows", cancelledBy: .client
        )
        let shown = items(.init(records: [record], appointments: [pending, cancelled]))
        let lines = ClientHistoryRotorEntries.lines(shown, formatters: formatters, now: TestClock.now)
        #expect(lines.map(\.id) == shown.map(\.id))
        #expect(lines.count == 3)
        #expect(lines[0].label.hasSuffix("Peel, Visit with no record"))
        #expect(lines[1].label.hasSuffix("Brows, Canceled booking"))
        #expect(lines[2].label.contains("Deep Cleansing"))
    }

    @Test("A change of About says so, with its field and its day (7G)")
    func change() {
        let shown = RecordTimelineBuilder.items(.init(changes: [makeChange(at: TestClock.now)], firstName: "Marina"))
        let lines = ClientHistoryRotorEntries.lines(shown, formatters: formatters, now: TestClock.now)
        let day = formatters.recentDate(TestClock.now, now: TestClock.now)
        #expect(lines.map(\.label) == ["About Marina changed, Home routine, \(day)"])
    }

    @Test("A stop never reads the middle dot or an isolate mark; an empty history has no stop")
    func clean() {
        let record = makeRecord(clientID: client, serviceName: "Glow \u{2068}·\u{2069} Facial")
        let lines = ClientHistoryRotorEntries.lines(
            items(.init(records: [record])), formatters: formatters, now: TestClock.now
        )
        #expect(lines.allSatisfy { !$0.label.contains("·") })
        #expect(lines.allSatisfy { !$0.label.unicodeScalars.contains { (0x2066...0x2069).contains($0.value) } })
        #expect(ClientHistoryRotorEntries.lines([], formatters: formatters, now: TestClock.now).isEmpty)
    }
}
