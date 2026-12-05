//
//  HomeToSort.swift
//  BelloHub
//

import Foundation

/// "To sort out" on Home (D162): everything that waits for her, one line by category, always in this order. Three
/// lines show; the rest is behind See all. Pure.
struct HomeToSort: Equatable, Sendable {
    /// One category. A category of one person says who; its line opens that one thing.
    enum Line: Equatable, Identifiable, Sendable {
        /// Booking and reschedule requests waiting for her answer.
        case requests(count: Int)
        /// A time opened up that people on the waiting list can take (HOME-08).
        case waitlist(count: Int)
        /// The one past visit still marked as booked: it is closed in place.
        case visitToClose(Appointment)
        case visitsToClose(count: Int)
        /// The one record still owed: its line opens the form.
        case record(RecordPending.Item)
        case records(count: Int)
        /// Visits she left with "Finish later" (item 7).
        case unfinishedVisits(count: Int)
        /// Visit reminders she can send (D31).
        case reminders(count: Int)
        /// Answers and health forms she has not seen; `clientID` when they are all from one client.
        case answers(count: Int, clientID: UUID?)
        /// Clients the queue suggests writing to: check-ins, reactions, returns, clients not back lately.
        case followUps(count: Int)
        case birthdays(count: Int)

        var id: String {
            switch self {
            case .requests: "requests"
            case .waitlist: "waitlist"
            case .visitToClose(let visit): "visitToClose.\(visit.id.uuidString)"
            case .visitsToClose: "visitsToClose"
            case .record(let item): "record.\(item.id)"
            case .records: "records"
            case .unfinishedVisits: "unfinishedVisits"
            case .reminders: "reminders"
            case .answers: "answers"
            case .followUps: "followUps"
            case .birthdays: "birthdays"
            }
        }

        /// Alerts lists it too. Answers to her forms wait only in the clients' records.
        var isInAlerts: Bool {
            if case .answers = self { false } else { true }
        }
    }

    /// What the list is made from.
    struct Input: Sendable {
        var requestCount = 0
        var waitlistCount = 0
        var toClose: [Appointment] = []
        var records = RecordPending.empty
        var queue = FollowUpQueue(rows: [], setAside: [])
        /// The client of each answer and health form not seen yet.
        var answerClients: [UUID] = []
    }

    /// How many lines Home shows before See all (D108: a list on Home never grows without end).
    static let shown = 3
    private static let followUpKinds: Set<FollowUpKind> = [.reactionFollowUp, .postVisit, .returnDue, .notBack]

    let lines: [Line]

    var isEmpty: Bool { lines.isEmpty }
    /// The lines Home shows.
    var first: [Line] { Array(lines.prefix(Self.shown)) }
    var showsSeeAll: Bool { lines.count > Self.shown }
    /// Alerts has everything she would look for; otherwise See all pushes the whole list.
    var seeAllIsAlerts: Bool { lines.allSatisfy(\.isInAlerts) }

    static func make(_ input: Input) -> HomeToSort {
        let active = input.queue.rows.flatMap(\.items)
        let reminders = active.count { $0.kind == .reminder }
        let unfinished = active.count { $0.kind == .unfinishedVisit }
        let followUps = clients(in: input.queue, with: followUpKinds)
        let birthdays = clients(in: input.queue, with: [.birthday])
        let lines = owed(input)
            + (unfinished > 0 ? [.unfinishedVisits(count: unfinished)] : [])
            + (reminders > 0 ? [.reminders(count: reminders)] : [])
            + answers(input.answerClients)
            + (followUps > 0 ? [.followUps(count: followUps)] : [])
            + (birthdays > 0 ? [.birthdays(count: birthdays)] : [])
        return HomeToSort(lines: lines)
    }

    // MARK: - Private

    /// What waits on the agenda and the records: requests, the waiting list, visits to close, records.
    private static func owed(_ input: Input) -> [Line] {
        var lines: [Line] = []
        if input.requestCount > 0 { lines.append(.requests(count: input.requestCount)) }
        if input.waitlistCount > 0 { lines.append(.waitlist(count: input.waitlistCount)) }
        if input.toClose.count == 1 {
            lines.append(.visitToClose(input.toClose[0]))
        } else if !input.toClose.isEmpty {
            lines.append(.visitsToClose(count: input.toClose.count))
        }
        if input.records.items.count == 1 {
            lines.append(.record(input.records.items[0]))
        } else if !input.records.isEmpty {
            lines.append(.records(count: input.records.items.count))
        }
        return lines
    }

    private static func answers(_ clients: [UUID]) -> [Line] {
        guard !clients.isEmpty else { return [] }
        let people = Set(clients)
        return [.answers(count: clients.count, clientID: people.count == 1 ? people.first : nil)]
    }

    private static func clients(in queue: FollowUpQueue, with kinds: Set<FollowUpKind>) -> Int {
        queue.rows.count { row in row.items.contains { kinds.contains($0.kind) } }
    }
}
