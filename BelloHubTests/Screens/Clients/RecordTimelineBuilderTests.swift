//
//  RecordTimelineBuilderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RecordTimelineBuilder")
struct RecordTimelineBuilderTests {
    private func makeInput() -> RecordTimelineBuilder.Input {
        let visit = makeVisitSummary(performedAt: TestClock.days(-10))
        let form = makeHealthForm(signedAt: TestClock.days(-20))
        return RecordTimelineBuilder.Input(
            timeline: ClientTimeline(entries: [.visit(visit)], lastVisit: visit, unlinkedPhotos: []),
            checkins: [makeKeptCheckin(sentAt: TestClock.days(-5))],
            waitingCheckins: [makeCheckinMessage(id: "w", clientID: UUID(), receivedAt: TestClock.days(-1))],
            forms: [form],
            newFormIDs: [form.id],
            links: [ClientFormLinkStatus(
                id: "l", formTitle: "Skin", isShared: true, at: TestClock.days(-3),
                link: makeFormLink(createdAt: TestClock.days(-3), sharedAt: TestClock.days(-3))
            )]
        )
    }

    @Test("Visits, check-ins, forms and links make one list, newest first")
    func oneListNewestFirst() {
        let items = RecordTimelineBuilder.items(makeInput())
        #expect(items.map(\.filter) == [.checkins, .answers, .checkins, .visits, .answers])
        #expect(items.map(\.date) == items.map(\.date).sorted(by: >))
    }

    @Test("A check-in still in Alerts and an unopened health form are new; the rest is not")
    func newness() {
        let items = RecordTimelineBuilder.items(makeInput())
        #expect(items.filter(\.isNew).map(\.id).sorted() == items.filter {
            if case .waitingCheckin = $0.content { return true }
            if case .healthForm = $0.content { return true }
            return false
        }.map(\.id).sorted())
    }

    @Test("Each chip shows its own kind, and All shows everything")
    func filters() {
        let items = RecordTimelineBuilder.items(makeInput())
        #expect(RecordTimelineBuilder.filtered(items, by: .all).count == items.count)
        #expect(RecordTimelineBuilder.filtered(items, by: .visits).count == 1)
        #expect(RecordTimelineBuilder.filtered(items, by: .answers).count == 2)
        #expect(RecordTimelineBuilder.filtered(items, by: .checkins).count == 2)
    }

    @Test("A change of About sits at the day it changed, under All only, and is never new (7G)")
    func changes() throws {
        var input = makeInput()
        input.firstName = "Marina"
        input.changes = [makeChange(key: "routine", at: TestClock.days(-4)),
                         makeChange(key: "routine", at: TestClock.days(-6), isFromAnswer: true)]
        let items = RecordTimelineBuilder.items(input)
        #expect(items.map(\.date) == items.map(\.date).sorted(by: >))
        #expect(items.map(\.id).filter { $0.hasPrefix("change.") } == ["change.routine", "change.answer.routine"])
        let change = try #require(items.first { $0.id == "change.routine" })
        #expect(change.date == TestClock.days(-4))
        #expect(change.content == .change(input.changes[0], firstName: "Marina"))
        #expect(!change.isNew)
        for filter in RecordTimelineFilter.allCases {
            let shown = RecordTimelineBuilder.filtered(items, by: filter).contains(change)
            #expect(shown == (filter == .all))
        }
        let newFirst = RecordTimelineBuilder.filtered(items, by: .all, newFirst: true)
        #expect(newFirst.filter(\.isNew).count == 2)
        #expect(newFirst.prefix(2).allSatisfy { $0.isNew })
    }

    @Test("Coming from Para ver, the new lines lead and each group keeps its order")
    func newFirst() {
        let items = RecordTimelineBuilder.items(makeInput())
        let ordered = RecordTimelineBuilder.filtered(items, by: .all, newFirst: true)
        #expect(ordered.prefix(2).allSatisfy { $0.isNew })
        #expect(ordered.dropFirst(2).allSatisfy { !$0.isNew })
        #expect(ordered.prefix(2).map(\.date) == ordered.prefix(2).map(\.date).sorted(by: >))
    }

    @Test("An undated health form goes to the end, or sits at the day it arrived")
    func undatedForm() {
        let form = makeHealthForm(signedAt: nil)
        var input = makeInput()
        input.forms = [form]
        #expect(RecordTimelineBuilder.items(input).last?.id == "healthForm.\(form.id.uuidString)")
        input.formArrivals = [form.id: TestClock.now]
        #expect(RecordTimelineBuilder.items(input).first?.id == "healthForm.\(form.id.uuidString)")
    }
}
