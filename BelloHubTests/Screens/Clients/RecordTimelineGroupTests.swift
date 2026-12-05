//
//  RecordTimelineGroupTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RecordTimelineGroup")
struct RecordTimelineGroupTests {
    private let client = UUID()
    private let calendar = TestClock.calendar()

    private func item(_ daysFromNow: Int, isNew: Bool = false) -> RecordTimelineItem {
        let appointment = makeAppointment(clientID: client, daysFromNow: daysFromNow)
        return RecordTimelineItem(content: .pendingRecord(appointment), isNew: isNew, date: appointment.startsAt)
    }

    private func month(of date: Date) -> RecordTimelineGroup.Title {
        .month(calendar.dateInterval(of: .month, for: date)?.start ?? date)
    }

    private func make(
        _ items: [RecordTimelineItem], next: Appointment? = nil, newFirst: Bool = false
    ) -> [RecordTimelineGroup] {
        RecordTimelineGroup.make(items: items, next: next, newFirst: newFirst, calendar: calendar)
    }

    @Test("Lines go under their months in the order they come, nothing lost")
    func months() {
        let items = [item(0), item(-1), item(-70), item(-400)]
        let groups = make(items)
        #expect(groups.flatMap(\.items) == items)
        #expect(groups.count >= 3)
        #expect(Set(groups.map(\.id)).count == groups.count)
        #expect(groups.allSatisfy { group in
            group.items.allSatisfy { month(of: $0.date) == group.title }
        })
    }

    @Test("Her next booking is the first line, in its own month")
    func next() {
        let ahead = makeAppointment(clientID: client, daysFromNow: 60, status: .confirmed)
        let groups = make([item(-1)], next: ahead)
        #expect(groups.first?.next == ahead)
        #expect(groups.first?.title == month(of: ahead.startsAt))
        #expect(groups.first?.items.isEmpty == true)
        #expect(make([], next: ahead).count == 1)
    }

    @Test("A booking in the month of the latest line shares its header")
    func nextInTheSameMonth() {
        let later = makeAppointment(clientID: client, daysFromNow: 0, hour: 23, status: .booked)
        let groups = make([item(0)], next: later)
        #expect(groups.count == 1)
        #expect(groups.first?.next == later)
        #expect(groups.first?.items.count == 1)
    }

    @Test("From the line that says there is something to see: the new ones, then the rest with the next booking")
    func newFirst() {
        let ahead = makeAppointment(clientID: client, daysFromNow: 5)
        let items = [item(-1, isNew: true), item(-2), item(-3, isNew: true)]
        let groups = make(items, next: ahead, newFirst: true)
        #expect(groups.map(\.title) == [.toSee, .before])
        #expect(groups[0].items.count == 2 && groups[0].next == nil)
        #expect(groups[1].items.count == 1 && groups[1].next == ahead)
        #expect(make([item(-2)], newFirst: true).map(\.title) != [.before], "nothing new: the months")
    }

    @Test("A line with no day at all goes under its own header")
    func noDay() {
        let undated = RecordTimelineItem(
            content: .pendingRecord(makeAppointment(clientID: client, daysFromNow: -3)),
            isNew: false, date: .distantPast
        )
        #expect(make([item(-1), undated]).map(\.title).last == .noDay)
    }

    @Test("An empty History has no groups")
    func empty() {
        #expect(make([]).isEmpty)
    }

    @Test("A short History is built at once; past the limit, lazily (headers and lines count)")
    func longHistory() {
        let short = [RecordTimelineGroup(title: .toSee, items: (0..<38).map { item(-$0) })]
        #expect(!RecordTimelineGroup.isLong(short), "1 header + 38 lines = 39")
        let atLimit = [RecordTimelineGroup(title: .toSee, items: (0..<39).map { item(-$0) })]
        #expect(!RecordTimelineGroup.isLong(atLimit), "1 header + 39 lines = 40")
        let long = [
            RecordTimelineGroup(title: .toSee, items: (0..<39).map { item(-$0) }),
            RecordTimelineGroup(title: .before)
        ]
        #expect(RecordTimelineGroup.isLong(long), "two headers + 39 lines = 41")
    }
}
