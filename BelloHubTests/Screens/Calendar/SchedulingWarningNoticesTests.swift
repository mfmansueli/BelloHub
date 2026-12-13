//
//  SchedulingWarningNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SchedulingWarningNotices")
struct SchedulingWarningNoticesTests {
    private func makeMatch() -> ContraindicationReport.Match {
        ContraindicationReport.Match(token: "pregnancy", questionKey: "pregnancy", optionKey: nil)
    }

    private let blocked = SchedulingWarning.blocked(
        label: "Lunch", interval: DateInterval(start: friday("12:00"), duration: 3_600)
    )
    private let afterClosing = SchedulingWarning.outsideHours(
        .afterClosing(start: friday("18:30"), closesAt: friday("19:00"))
    )
    private let beforeOpening = SchedulingWarning.outsideHours(
        .beforeOpening(start: friday("08:00"), opensAt: friday("09:00"))
    )

    private func makeQuietWarnings() -> [SchedulingWarning] {
        [
            .inThePast, blocked, .dayOff, .closedDay, afterClosing, .insideBreak(label: "Lunch"),
            .buffer(minutes: 15, neighbour: UUID()), .noHealthForm, .cancelsOften(cancelled: 2, noShows: 1)
        ]
    }

    @Test("The client's safety weighs most, an overlap blocks, and everything else only informs")
    func levels() {
        #expect(SchedulingWarningNotices.level(of: .missingPatchTest(hoursBefore: 48)) == .safety)
        #expect(SchedulingWarningNotices.level(of: .patchTestReaction) == .safety)
        #expect(SchedulingWarningNotices.level(of: .contraindicated([makeMatch()])) == .safety)
        #expect(SchedulingWarningNotices.level(of: .overlap(with: UUID())) == .blocking)
        #expect(makeQuietWarnings().allSatisfy { SchedulingWarningNotices.level(of: $0) == .status })
    }

    @Test("The cards are the safety warnings first, then the overlap, and no quiet warning")
    func cards() {
        let overlap = SchedulingWarning.overlap(with: UUID())
        let warnings: [SchedulingWarning] = [blocked, overlap, .noHealthForm, .patchTestReaction, .inThePast]
        #expect(SchedulingWarningNotices.cards(warnings) == [.patchTestReaction, overlap])
    }

    @Test("Every quiet warning becomes a line, in the engine's order, and none of the cards does")
    func lines() {
        let overlap = SchedulingWarning.overlap(with: UUID())
        let warnings: [SchedulingWarning] = [
            beforeOpening, overlap, .missingPatchTest(hoursBefore: 24),
            .cancelsOften(cancelled: 1, noShows: 0)
        ]
        #expect(SchedulingWarningNotices.lines(warnings) == [
            .warning(beforeOpening), .warning(.cancelsOften(cancelled: 1, noShows: 0))
        ])
    }

    @Test("Some checks are missing is the last line, and alone when no warning only informs")
    func incompleteLast() {
        #expect(SchedulingWarningNotices.lines([blocked], isIncomplete: true) == [.warning(blocked), .incomplete])
        #expect(SchedulingWarningNotices.lines([.patchTestReaction], isIncomplete: true) == [.incomplete])
        #expect(SchedulingWarningNotices.lines([blocked], isIncomplete: false) == [.warning(blocked)])
    }

    @Test("Four quiet warnings make one stack of four lines, not four cards")
    func quietWarningsFold() {
        let warnings: [SchedulingWarning] = [
            afterClosing, .buffer(minutes: 10, neighbour: UUID()), .noHealthForm,
            .cancelsOften(cancelled: 3, noShows: 0)
        ]
        #expect(SchedulingWarningNotices.cards(warnings).isEmpty)
        #expect(SchedulingWarningNotices.lines(warnings).count == 4)
    }
}
