//
//  BookingRequestHealthFormStepTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A30 (D237): after she accepts a new client's request, the health form is the next step.
@MainActor
@Suite("BookingRequestViewModel health form step")
struct BookingRequestHealthFormStepTests {
    private func makeModel(_ booking: IncomingBooking) async -> (BookingRequestViewModel, InboxRig) {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [booking]))
        await rig.start()
        return (BookingRequestViewModel(bookingID: booking.id, sync: rig.sync, vault: rig.vault), rig)
    }

    @Test("A30: once a new client is accepted and her visit is on the calendar, the next step is the health form")
    func healthFormStepForANewClient() async throws {
        let (model, rig) = await makeModel(makeIncomingBooking(reason: .newClient))
        defer { rig.cleanUp() }
        await model.loadAsync()
        #expect(model.healthFormStep == nil, "nothing before she answers")
        model.approve()
        #expect(await Wait.untilMain { model.phase == .accepted && model.nextSteps.openVisitID != nil })
        await model.readAcceptedClient()
        let visitID = try #require(model.nextSteps.openVisitID)
        let step = try #require(model.healthFormStep)
        #expect(step.kind == .healthForm(appointmentID: visitID))
        let visit = try #require(try await rig.vault.repository?.appointment(id: visitID))
        #expect(step.clientID == visit.clientID)
    }

    @Test("A30: a client she already has, or one who already sent the form from the page, gets no health form step")
    func noHealthFormStep() async throws {
        let (known, knownRig) = await makeModel(makeIncomingBooking(reason: .noShowLimit))
        defer { knownRig.cleanUp() }
        let repository = try #require(knownRig.vault.repository)
        try await repository.save(Client(name: "Ana Costa", phoneE164: "+5511981234410", createdAt: TestClock.now))
        await known.loadAsync()
        known.approve()
        #expect(await Wait.untilMain { known.phase == .accepted && known.nextSteps.openVisitID != nil })
        await known.readAcceptedClient()
        #expect(known.healthFormStep == nil)

        var answered = makeIncomingBooking(id: "bk-2", reason: .newClient)
        answered.intakeSubmittedAt = TestClock.now
        let (model, rig) = await makeModel(answered)
        defer { rig.cleanUp() }
        await model.loadAsync()
        model.approve()
        #expect(await Wait.untilMain { model.phase == .accepted && model.nextSteps.openVisitID != nil })
        await model.readAcceptedClient()
        #expect(model.healthFormStep == nil)
    }
}
