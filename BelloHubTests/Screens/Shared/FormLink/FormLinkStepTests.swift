//
//  FormLinkStepTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The history on a link's status: only what the app knows happened, in order.
@Suite("FormLinkStep")
struct FormLinkStepTests {
    private func kinds(_ link: FormLink, now: Date = formsNow) -> [FormLinkStep.Kind] {
        FormLinkStep.steps(for: link, now: now).map(\.kind)
    }

    @Test("Made and not sent says what is missing is hers")
    func created() {
        #expect(kinds(makeFormLink()) == [.created, .notSent, .waiting])
    }

    @Test("Copied and shared each say how, then wait")
    func shared() {
        #expect(kinds(FormLinkRules.shared(makeFormLink(), via: .copy, now: formsNow))
            == [.created, .shared(.copy), .waiting])
        #expect(kinds(FormLinkRules.shared(makeFormLink(), via: .whatsApp, now: formsNow))
            == [.created, .shared(.whatsApp), .waiting])
    }

    @Test("Answered and expired end the history")
    func ended() {
        #expect(kinds(makeFormLink(answeredAt: formsNow)) == [.created, .answered])
        let link = makeFormLink()
        #expect(kinds(link, now: link.expiresAt.addingTimeInterval(1)) == [.created, .expired])
    }

    @Test("Turning it off waits for the server; then it is ended")
    func cancelled() {
        var link = makeFormLink()
        link.cancelRequestedAt = formsNow
        #expect(kinds(link) == [.cancelRequested, .waitingToEnd])
        link.cancelledAt = formsNow
        #expect(kinds(link).last == .ended)
    }

    @Test("Only the next thing waited for is current; what comes later is quiet")
    func marks() {
        let steps = FormLinkStep.steps(for: makeFormLink(), now: formsNow)
        let next = steps.first(where: \.isAhead)
        #expect(steps.map { $0.mark(isNext: $0 == next) } == [.done, .current, .later])
    }

    @Test("An answer that came while it was being turned off is told, with both")
    func raced() {
        var link = makeFormLink(answeredAt: formsNow)
        link.cancelRequestedAt = formsNow
        #expect(kinds(link) == [.cancelRequested, .answered])
        link.cancelledAt = formsNow
        #expect(kinds(link) == [.cancelRequested, .answered, .closed])
    }
}
