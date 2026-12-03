//
//  VisitCorrectionMarksTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitCorrectionMarks")
struct VisitCorrectionMarksTests {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .gmt
        return calendar
    }

    private func makeCorrection(_ key: String, daysBack: Double, reason: String?) -> RecordCorrection {
        RecordCorrection(
            id: UUID(), recordID: UUID(), createdAt: now.addingTimeInterval(-daysBack * 86_400), fieldKey: key,
            oldValue: "a", newValue: "b", reason: reason
        )
    }

    @Test("The latest correction of the field gives the line, in whole days")
    func latestWins() {
        let corrections = [
            makeCorrection("notes", daysBack: 5, reason: "Typed it wrong"),
            makeCorrection("notes", daysBack: 2, reason: "Forgot to note it"),
            makeCorrection("aftercare", daysBack: 1, reason: "Other field")
        ]
        let mark = VisitCorrectionMarks.mark(fieldKey: "notes", in: corrections, now: now, calendar: calendar)
        #expect(mark == .init(daysAgo: 2, reason: "Forgot to note it", oldValue: "a"))
    }

    @Test("A field never corrected, or corrected without a reason, has no line")
    func noLine() {
        let corrections = [makeCorrection("visitDay", daysBack: 1, reason: "  ")]
        #expect(VisitCorrectionMarks.mark(fieldKey: "notes", in: corrections, now: now, calendar: calendar) == nil)
        #expect(VisitCorrectionMarks.mark(fieldKey: "visitDay", in: corrections, now: now, calendar: calendar) == nil)
    }

    @Test("Corrected earlier today reads zero days")
    func today() {
        let corrections = [makeCorrection("notes", daysBack: 0.01, reason: "Client remembered later")]
        let mark = VisitCorrectionMarks.mark(fieldKey: "notes", in: corrections, now: now, calendar: calendar)
        #expect(mark?.daysAgo == 0)
    }

    @Test("The header's chip counts from the latest correction of any field")
    func latestOfAny() {
        let corrections = [
            makeCorrection("notes", daysBack: 5, reason: "Typed it wrong"),
            makeCorrection("aftercare", daysBack: 1, reason: nil)
        ]
        #expect(VisitCorrectionMarks.daysSinceLatest(in: corrections, now: now, calendar: calendar) == 1)
        #expect(VisitCorrectionMarks.daysSinceLatest(in: [], now: now, calendar: calendar) == nil)
    }
}
