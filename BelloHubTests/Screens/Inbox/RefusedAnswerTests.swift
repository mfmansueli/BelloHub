//
//  RefusedAnswerTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("RefusedAnswer")
struct RefusedAnswerTests {
    @Test("A refused answer to a request the server shows answered came from another device", arguments: [
        InboxRequestPhase.accepted, .declined
    ])
    func answeredElsewhere(phase: InboxRequestPhase) {
        #expect(RefusedAnswer.answeredElsewhere(phase: phase, refused: true))
        #expect(RefusedAnswer.failure(phase: phase, refused: true, lastFailure: nil) == nil)
    }

    @Test("Without a refusal an answered request says nothing more")
    func notRefused() {
        #expect(!RefusedAnswer.answeredElsewhere(phase: .accepted, refused: false))
        #expect(RefusedAnswer.failure(phase: .open, refused: false, lastFailure: nil) == nil)
    }

    @Test("A refusal while the request still waits is a failure, not another device's answer", arguments: [
        InboxRequestPhase.open, .slotTaken
    ])
    func stillWaiting(phase: InboxRequestPhase) {
        #expect(!RefusedAnswer.answeredElsewhere(phase: phase, refused: true))
        #expect(RefusedAnswer.failure(phase: phase, refused: true, lastFailure: nil) == .rejected)
    }

    @Test("While the next sync runs, or once the client withdrew or the visit changed, nothing is claimed", arguments: [
        InboxRequestPhase.loading, .sending, .withdrawn, .visitChanged, .missing
    ])
    func nothingClaimed(phase: InboxRequestPhase) {
        #expect(!RefusedAnswer.answeredElsewhere(phase: phase, refused: true))
        #expect(RefusedAnswer.failure(phase: phase, refused: true, lastFailure: nil) == nil)
    }

    @Test("A failure the network caused is shown as it is")
    func lastFailureWins() {
        #expect(RefusedAnswer.failure(phase: .open, refused: false, lastFailure: .busy) == .busy)
    }
}
