//
//  HomeToSortTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "To sort out" on Home (D162): its lines, their order and what is left out.
@Suite("HomeToSort")
struct HomeToSortTests {
    private let ana = makeClient(name: "Ana Costa")
    private let bea = makeClient(name: "Beatriz Lima")

    private func queue(_ rows: [(Client, [FollowUpKind])]) -> FollowUpQueue {
        FollowUpQueue(
            rows: rows.map { client, kinds in
                FollowUpQueue.Row(client: client, items: kinds.map { kind in
                    FollowUpItem(
                        kind: kind, clientID: client.id, occurrence: "\(kind):\(client.id)", due: TestClock.now,
                        reason: .notBack(daysSinceLastVisit: 70)
                    )
                })
            },
            setAside: []
        )
    }

    private func record(_ kind: RecordPending.Kind) -> RecordPending.Item {
        RecordPending.Item(
            kind: kind, clientID: ana.id, appointmentID: UUID(), recordID: kind == .draft ? UUID() : nil,
            serviceID: nil, serviceName: "Peel", date: TestClock.now
        )
    }

    private func visit() -> Appointment {
        makeVisit(clientID: ana.id, start: TestClock.date("2026-09-30 13:00"))
    }

    @Test("The order never changes: requests, waiting list, to close, record, unfinished, reminders, answers, people")
    func order() {
        let toSort = HomeToSort.make(HomeToSort.Input(
            requestCount: 3, waitlistCount: 1, toClose: [visit(), visit()],
            records: RecordPending(items: [record(.unwritten), record(.draft)]),
            queue: queue([(ana, [.reminder, .returnDue, .birthday]), (bea, [.unfinishedVisit, .notBack])]),
            answerClients: [ana.id, bea.id]
        ))

        #expect(toSort.lines.map(\.id) == [
            "requests", "waitlist", "visitsToClose", "records", "unfinishedVisits", "reminders", "answers",
            "followUps", "birthdays"
        ])
        #expect(toSort.first.count == HomeToSort.shown)
        #expect(toSort.showsSeeAll)
    }

    @Test("Nothing to sort out is an empty list")
    func nothing() {
        let toSort = HomeToSort.make(HomeToSort.Input())

        #expect(toSort.isEmpty && !toSort.showsSeeAll)
    }

    @Test("One visit to close is closed in place; several are a count")
    func visitsToClose() {
        let one = visit()

        #expect(HomeToSort.make(.init(toClose: [one])).lines == [.visitToClose(one)])
        #expect(HomeToSort.make(.init(toClose: [one, visit()])).lines == [.visitsToClose(count: 2)])
    }

    @Test("One record opens its form; several are a count")
    func records() {
        let draft = record(.draft)

        #expect(HomeToSort.make(.init(records: RecordPending(items: [draft]))).lines == [.record(draft)])
        #expect(
            HomeToSort.make(.init(records: RecordPending(items: [draft, record(.unwritten)]))).lines
                == [.records(count: 2)]
        )
    }

    @Test("People are counted once, whatever brings them; birthdays and reminders have their own lines")
    func people() {
        let toSort = HomeToSort.make(.init(queue: queue([
            (ana, [.reminder]), (bea, [.returnDue, .postVisit]), (makeClient(name: "Cristina Alves"), [.birthday])
        ])))

        #expect(toSort.lines == [.reminders(count: 1), .followUps(count: 1), .birthdays(count: 1)])
    }

    @Test("Answers of one client open her record; See all opens Alerts only when Alerts has every line")
    func answers() {
        let one = HomeToSort.make(.init(answerClients: [ana.id, ana.id]))
        let two = HomeToSort.make(.init(answerClients: [ana.id, bea.id]))

        #expect(one.lines == [.answers(count: 2, clientID: ana.id)])
        #expect(two.lines == [.answers(count: 2, clientID: nil)])
        #expect(!two.seeAllIsAlerts)
        #expect(HomeToSort.make(.init(requestCount: 1)).seeAllIsAlerts)
    }
}
