//
//  RecordChangesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RecordChanges")
struct RecordChangesTests {
    @Test("A field compares its first answer with its latest, only when they differ")
    func firstAgainstLatest() {
        let visits = [
            makeVisitSummary(performedAt: TestClock.days(-90), fields: ["skin": "Oily", "same": "A"]),
            makeVisitSummary(performedAt: TestClock.days(-40), fields: ["skin": "Mixed"]),
            makeVisitSummary(performedAt: TestClock.days(-10), fields: ["skin": "Dry", "same": "a "])
        ]
        let changes = RecordChanges.changes(visits: visits)
        #expect(changes.map(\.key) == ["skin"])
        #expect(changes.first?.from.entry.value == "Oily")
        #expect(changes.first?.to.entry.value == "Dry")
        #expect(changes.first?.isFromAnswer == false, "a visit's change has no answer behind it")
        #expect(changes.first?.visitID == visits[2].id, "the line opens the latest visit")
    }

    @Test("Drafts and a field answered once are left out")
    func draftsAndSingleAnswers() {
        let visits = [
            makeVisitSummary(performedAt: TestClock.days(-30), fields: ["skin": "Oily", "once": "x"]),
            makeVisitSummary(performedAt: TestClock.days(-1), fields: ["skin": "Dry"], state: .draft)
        ]
        #expect(RecordChanges.changes(visits: visits).isEmpty)
    }

    @Test("The same options in another order are the same answer")
    func optionOrder() {
        let visits = [
            makeVisitSummary(performedAt: TestClock.days(-30), fields: ["area": "Cheeks\nForehead"]),
            makeVisitSummary(performedAt: TestClock.days(-1), fields: ["area": "Forehead\nCheeks"])
        ]
        #expect(RecordChanges.changes(visits: visits).isEmpty)
    }

    @Test("The most recent changes come first, at most three, after FORMS-C's rows")
    func orderAndLimit() {
        let visits = [
            makeVisitSummary(performedAt: TestClock.days(-60), fields: ["a": "1", "b": "1", "c": "1", "d": "1"]),
            makeVisitSummary(performedAt: TestClock.days(-20), fields: ["a": "2", "b": "2"]),
            makeVisitSummary(performedAt: TestClock.days(-5), fields: ["c": "2", "d": "2"])
        ]
        #expect(RecordChanges.changes(visits: visits).map(\.key) == ["d", "c", "b"])
        let entry = RecordFieldEntry(key: "form", name: "Skin follow-up", kind: .text, value: "7")
        let extra = RecordChange(
            key: "form", name: "Skin follow-up", from: .init(date: TestClock.days(-9), entry: entry),
            to: .init(date: TestClock.days(-1), entry: entry)
        )
        #expect(RecordChanges.changes(visits: visits, extra: [extra]).map(\.key) == ["form", "d", "c"])
    }
}
