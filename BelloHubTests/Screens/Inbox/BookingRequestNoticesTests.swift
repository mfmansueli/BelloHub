//
//  BookingRequestNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("BookingRequestNotices")
struct BookingRequestNoticesTests {
    private func makeNotices(
        unverified: Bool = false, error: Bool = false, reason: BookingRequestReason? = nil, outcome: Bool = false
    ) -> [BookingRequestNotice] {
        BookingRequestNotices.ordered(isUnverified: unverified, hasError: error, reason: reason, hasOutcome: outcome)
    }

    @Test("Not verified comes first, then the failed answer, then why it waits")
    func order() {
        #expect(makeNotices(unverified: true, error: true, reason: .noShowLimit) == [
            .unverified, .error, .reason(.noShowLimit)
        ])
    }

    @Test("A failed answer goes above the reason, whatever the reason")
    func errorAboveReason() {
        #expect(makeNotices(error: true, reason: .newClient) == [.error, .reason(.newClient)])
        #expect(makeNotices(error: true, reason: .planNeeded) == [.error, .reason(.planNeeded)])
    }

    @Test("Her no-show rule and the plan ask something of her; held and new client only explain",
          arguments: [(BookingRequestReason.noShowLimit, NoticeLevel.action), (.planNeeded, .action),
                      (.heldForPlan, .status), (.newClient, .status)])
    func reasonLevels(reason: BookingRequestReason, level: NoticeLevel) {
        #expect(BookingRequestNotices.level(of: reason) == level)
    }

    @Test("Once answered, the outcome is the one notice")
    func outcomeAlone() {
        #expect(makeNotices(outcome: true) == [.outcome])
    }

    @Test("A reason that only explains stays above the outcome when both apply")
    func reasonBeforeOutcome() {
        #expect(makeNotices(reason: .newClient, outcome: true) == [.reason(.newClient), .outcome])
    }

    @Test("Nothing to say: no notice")
    func empty() {
        #expect(makeNotices().isEmpty)
    }
}
