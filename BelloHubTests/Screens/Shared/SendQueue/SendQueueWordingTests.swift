//
//  SendQueueWordingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the queue's rows and lines say (D176): one line per message, late and waiting marks, the summary under
/// Alerts' rows and the calm line.
@Suite("SendQueueWording")
struct SendQueueWordingTests {
    private let lia = makeQueueClient()
    private let wording = SendQueueWording(
        formatters: Formatters(locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "USD"),
        now: TestClock.now
    )

    private func item(_ kind: SendQueueKind, due: String, id: String = UUID().uuidString) -> SendQueueItem {
        var item = SendQueueItem(kind: kind, client: lia, occurrence: id, due: TestClock.date(due))
        item.serviceName = "Glow Facial"
        return item
    }

    @Test("A late message says so; a waiting one says for how long; one on time says nothing")
    func status() {
        #expect(wording.status(item(.aftercare, due: "2026-09-30 12:00")) == "Late")
        #expect(wording.status(item(.returnDue, due: "2026-09-22 10:00")) == "Waiting for 9 days")
        #expect(wording.status(item(.aftercare, due: "2026-10-01 11:00")) == nil)
    }

    @Test("The reminder line says today or tomorrow when it can")
    func reminderMoment() {
        var row = item(.reminder, due: "2026-10-01 10:00")
        row.visitStart = TestClock.date("2026-10-02 14:00")

        #expect(wording.line(row).hasPrefix("Reminder · tomorrow, "))
        row.visitStart = TestClock.date("2026-10-01 16:00")
        #expect(wording.line(row).hasPrefix("Reminder · today, "))
    }

    @Test("A reminder ready earlier today says when; one ready yesterday or still ahead does not (MR-G3)")
    func readyAt() {
        var row = item(.reminder, due: "2026-10-01 10:00")
        row.visitStart = TestClock.date("2026-10-02 14:00")
        #expect(wording.line(row).contains(" · ready at 10:00"))

        row.due = TestClock.date("2026-09-30 18:00")
        #expect(!wording.line(row).contains("ready at"))
        row.due = TestClock.date("2026-10-01 18:00")
        #expect(!wording.line(row).contains("ready at"))
    }

    @Test("Aftercare says when today's visit ended; a visit from yesterday does not (MR-G3)")
    func endedAt() {
        var row = item(.aftercare, due: "2026-10-01 13:00")
        row.visitEnd = TestClock.date("2026-10-01 11:00")
        #expect(wording.line(row).contains("Glow Facial") && wording.line(row).contains(" · ended at 11:00"))

        row.visitEnd = TestClock.date("2026-09-30 11:00")
        #expect(!wording.line(row).contains("ended at"))
    }

    @Test("No phone on file replaces the reason")
    func noPhone() {
        let nina = makeQueueClient(name: "Nina Prado", phone: nil)
        let row = SendQueueItem(kind: .aftercare, client: nina, occurrence: "a", due: TestClock.now)

        #expect(wording.line(row) == "No phone on file")
    }

    @Test("A merged message names the other kinds")
    func merged() {
        var row = item(.reminder, due: "2026-10-01 10:00")
        row.visitStart = TestClock.date("2026-10-02 14:00")
        row.mergedKinds = [.birthday]

        #expect(wording.line(row).hasSuffix("+ Birthday"))
    }

    @Test("The summary counts the rest now and later today; the calm line names the next time")
    func summaryAndCalm() {
        var queue = SendQueue()
        queue.now = (0..<5).map { item(.aftercare, due: "2026-10-01 10:00", id: "n\($0)") }
        queue.laterToday = [item(.reminder, due: "2026-10-01 18:00")]
        let summary = wording.summary(queue, shown: 3) ?? ""

        #expect(summary.hasPrefix("2 more now · 1 later today · next: "))
        #expect(wording.summary(SendQueue(now: Array(queue.now.prefix(3))), shown: 3) == nil)

        let calm = SendQueue(laterToday: queue.laterToday)
        #expect(wording.calm(calm).hasPrefix("Nothing to send now. Next: "))
        #expect(wording.calm(.empty) == "Nothing to send now.")
    }
}
