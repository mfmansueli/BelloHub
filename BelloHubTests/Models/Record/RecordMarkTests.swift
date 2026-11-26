//
//  RecordMarkTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// FT-03: Home, Alerts, the reminders and the client list read a record's visit day as corrected, like its own screens.
@Suite("RecordMark")
struct RecordMarkTests {
    private func makeRecord(performedAt: Date? = TestClock.days(-10)) -> TreatmentRecord {
        TreatmentRecord(
            clientID: UUID(), serviceName: "Glow", createdAt: TestClock.days(-9), performedAt: performedAt,
            source: .manual, aiAssisted: false
        )
    }

    private func makeDayCorrection(
        _ record: TreatmentRecord, day: Date?, at createdAt: Date, field: String = RecordCurrentValues.performedAtKey
    ) -> RecordCorrectionMark {
        RecordCorrectionMark(recordID: record.id, createdAt: createdAt, fieldKey: field, visitDay: day)
    }

    @Test("The latest visit-day correction wins; other fields and other records change nothing")
    func latestDayWins() {
        let record = makeRecord()
        let other = makeRecord()
        let corrections = [
            makeDayCorrection(record, day: TestClock.days(-12), at: TestClock.days(-5)),
            makeDayCorrection(record, day: TestClock.days(-11), at: TestClock.days(-2)),
            makeDayCorrection(record, day: TestClock.days(-30), at: TestClock.days(-1), field: "notes")
        ]

        let marks = RecordMark.applying(corrections, to: [RecordMark(record), RecordMark(other)])

        #expect(marks[0].performedAt == TestClock.days(-11) && marks[0].visitDate == TestClock.days(-11))
        #expect(marks[1].performedAt == other.performedAt)
    }

    @Test("A correction from before the day was kept in the clear leaves the mark as the record says")
    func olderCorrectionIsNotSeen() {
        let record = makeRecord(performedAt: nil)
        let marks = RecordMark.applying(
            [makeDayCorrection(record, day: nil, at: TestClock.now)], to: [RecordMark(record)]
        )

        #expect(marks[0].performedAt == nil && marks[0].visitDate == record.createdAt)
    }

    @Test("A visit-day correction keeps its new day outside the sealed part")
    func dayIsClear() {
        #expect(!RecordCorrection.sensitiveKeys.contains("visitDay"))
        #expect(RecordCorrection.sensitiveKeys.contains("newValue"))
    }
}
