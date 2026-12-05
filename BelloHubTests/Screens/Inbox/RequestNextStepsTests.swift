//
//  RequestNextStepsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// HOME-04: once she answered a booking request the screen offers what comes next, never a bare sentence.
@Suite("RequestNextSteps")
struct RequestNextStepsTests {
    private let phone = "+5511981234410"

    @Test("Approved: Open visit and a message about the visit once it is on her calendar")
    func approvedWithVisit() {
        let visit = UUID()
        let steps = RequestNextSteps.make(phase: .accepted, visitID: visit, clientID: UUID(), phone: phone)

        #expect(steps.openVisitID == visit)
        #expect(steps.message == .visit(visit))
    }

    @Test("Approved before the visit arrived: a message to her client, or a chat with the number")
    func approvedBeforeTheVisit() {
        let client = UUID()
        #expect(RequestNextSteps.make(phase: .accepted, visitID: nil, clientID: client, phone: phone)
            == RequestNextSteps(openVisitID: nil, message: .client(client)))
        #expect(RequestNextSteps.make(phase: .accepted, visitID: nil, clientID: nil, phone: phone).message
            == .whatsApp(phoneE164: phone))
    }

    @Test("Declined: nothing to open, only a message")
    func declined() {
        let steps = RequestNextSteps.make(phase: .declined, visitID: nil, clientID: nil, phone: phone)

        #expect(steps.openVisitID == nil)
        #expect(steps.message == .whatsApp(phoneE164: phone))
    }

    @Test("No chat with a number WhatsApp cannot open")
    func badNumber() {
        for phone in ["12", "+0123456789", "+99912345678", "+55 11 98123-4410", "+5511981234410 x9"] {
            #expect(RequestNextSteps.make(phase: .declined, visitID: nil, clientID: nil, phone: phone).isEmpty)
        }
    }

    @Test("Still open, on its way or withdrawn: nothing yet")
    func notAnswered() {
        for phase in [InboxRequestPhase.open, .sending, .withdrawn, .loading, .missing, .slotTaken] {
            #expect(RequestNextSteps.make(phase: phase, visitID: UUID(), clientID: UUID(), phone: phone).isEmpty)
        }
    }
}
