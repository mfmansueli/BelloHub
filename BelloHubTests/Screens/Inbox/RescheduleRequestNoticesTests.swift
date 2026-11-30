//
//  RescheduleRequestNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("RescheduleRequestNotices")
struct RescheduleRequestNoticesTests {
    private func makeNotices(
        _ phase: InboxRequestPhase, error: Bool = false, late: Bool = false
    ) -> [RescheduleRequestNotice] {
        RescheduleRequestNotices.ordered(phase: phase, hasError: error, isLate: late)
    }

    @Test("A failed answer first, then the taken time, then the late request")
    func order() {
        #expect(makeNotices(.slotTaken, error: true, late: true) == [.error, .slotTaken, .late])
    }

    @Test("An open request that came late says only that")
    func lateOnly() {
        #expect(makeNotices(.open, late: true) == [.late])
        #expect(makeNotices(.open).isEmpty)
    }

    @Test("A request closed by a change to the visit shows the closed line, with no error and no late line")
    func closed() {
        #expect(makeNotices(.visitChanged, error: true, late: true) == [.closed])
    }

    @Test("Once answered, the outcome is the one notice",
          arguments: [InboxRequestPhase.sending, .accepted, .declined, .withdrawn])
    func outcome(phase: InboxRequestPhase) {
        #expect(makeNotices(phase, error: true, late: true) == [.outcome])
    }

    @Test("While loading or missing there is nothing to say", arguments: [InboxRequestPhase.loading, .missing])
    func nothing(phase: InboxRequestPhase) {
        #expect(makeNotices(phase, error: true, late: true).isEmpty)
    }
}
