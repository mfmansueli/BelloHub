//
//  BookingRequestViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("BookingRequestViewModel")
struct BookingRequestViewModelTests {
    private func makeModel(
        _ booking: IncomingBooking = makeIncomingBooking(reason: .noShowLimit)
    ) async -> (BookingRequestViewModel, InboxRig) {
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [booking]))
        await rig.start()
        return (BookingRequestViewModel(bookingID: booking.id, sync: rig.sync, vault: rig.vault), rig)
    }

    @Test("Approving with the count reset sends the reset first, then the approval, and ends approved")
    func approveWithReset() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        #expect(model.phase == .open && model.offersCountReset)
        model.resetsCount = true
        model.approve()
        #expect(model.phase == .sending, "the answer shows as on its way at once")
        #expect(await Wait.untilMain { model.phase == .accepted })
        #expect(await rig.repository.writes == [
            "resetNoShowCount:+5511981234410", "respondBookingRequest:bk-1:true"
        ])
    }

    @Test("The count is not reset when the switch is off or the request waits for another reason")
    func noReset() async {
        let (model, rig) = await makeModel(makeIncomingBooking(reason: .newClient))
        defer { rig.cleanUp() }
        #expect(!model.offersCountReset)
        model.resetsCount = true
        model.approve()
        #expect(await Wait.untilMain { model.phase == .accepted })
        #expect(await rig.repository.writes == ["respondBookingRequest:bk-1:true"])
    }

    @Test("Declining ends declined and nothing is approved")
    func decline() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        model.decline()
        #expect(await Wait.untilMain { model.phase == .declined })
        #expect(await rig.repository.writes == ["respondBookingRequest:bk-1:false"])
        model.approve()
        #expect(await rig.repository.writes.count == 1, "a declined request cannot be approved again")
    }

    @Test("Decline asks first: nothing is sent until she confirms, and Suggest instead opens the suggestion (HOME-04)")
    func declineAsksFirst() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        model.askToDecline()
        #expect(model.confirmsDecline)
        #expect(await rig.repository.writes.isEmpty, "nothing sent before she confirms")

        model.suggestInsteadOfDeclining()
        #expect(!model.confirmsDecline)
        #expect(model.isSuggestSheetPresented)
        #expect(await rig.repository.writes.isEmpty)
    }

    @Test("Once declined, the screen offers a message to the client, never Open visit (HOME-04)")
    func declinedOffersAMessage() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        model.decline()
        #expect(await Wait.untilMain { model.phase == .declined })

        #expect(model.nextSteps.openVisitID == nil)
        #expect(model.nextSteps.message != nil)
        #expect(!model.clientFirstName.isEmpty)
    }

    // MARK: - The free registrations (D61)

    private struct GateRig {
        let model: BookingRequestViewModel
        let rig: InboxRig
        let gate: FakeClientRegistrar
        let plan: FakeSubscriptionStatus
    }

    private func makeGated(needsPlan: Bool, hasPlan: Bool = false) async -> GateRig {
        let booking = makeIncomingBooking(reason: .freeRegistrationsUsed)
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [booking]))
        await rig.start()
        let gate = FakeClientRegistrar()
        gate.needsPlan = needsPlan
        let plan = FakeSubscriptionStatus(hasActivePlan: hasPlan)
        let model = BookingRequestViewModel(
            bookingID: booking.id, sync: rig.sync, vault: rig.vault, registration: gate, subscription: plan
        )
        return GateRig(model: model, rig: rig, gate: gate, plan: plan)
    }

    @Test("A new client past the free registrations opens the paywall, and once bought the approval goes by itself")
    func newClientNeedsThePlan() async {
        let gated = await makeGated(needsPlan: true)
        defer { gated.rig.cleanUp() }
        let model = gated.model
        await model.loadAsync()
        #expect(model.reason == .planNeeded)

        model.approve()
        #expect(model.isPaywallPresented && model.approvesAfterPlan)
        #expect(await gated.rig.repository.writes.isEmpty, "nothing is sent without the plan")

        gated.gate.needsPlan = false
        gated.plan.hasActivePlan = true
        await model.planChangedAsync()
        #expect(await Wait.untilMain { model.phase == .accepted })
        #expect(await gated.rig.repository.writes == ["respondBookingRequest:bk-1:true"])
    }

    @Test("Closing the paywall without a plan sends nothing and leaves the request open")
    func paywallClosedWithoutPlan() async {
        let gated = await makeGated(needsPlan: true)
        defer { gated.rig.cleanUp() }
        let model = gated.model
        await model.loadAsync()
        model.approve()
        model.paywallClosed()
        #expect(await Wait.untilMain { !model.approvesAfterPlan })
        #expect(model.phase == .open)
        #expect(await gated.rig.repository.writes.isEmpty)
    }

    @Test("Approving before the gate was read reads it first, then opens the paywall")
    func approveBeforeLoad() async {
        let gated = await makeGated(needsPlan: true)
        defer { gated.rig.cleanUp() }
        gated.model.approve()
        #expect(await Wait.untilMain { gated.model.isPaywallPresented })
        #expect(await gated.rig.repository.writes.isEmpty)
    }

    @Test("A paying professional approves a held new client at once; the notice says she can")
    func payingApprovesAtOnce() async {
        let gated = await makeGated(needsPlan: false, hasPlan: true)
        defer { gated.rig.cleanUp() }
        await gated.model.loadAsync()
        #expect(gated.model.reason == .heldForPlan)
        gated.model.approve()
        #expect(!gated.model.isPaywallPresented)
        #expect(await Wait.untilMain { gated.model.phase == .accepted })
    }

    @Test("A client she already has is approved at once, even with the free registrations used")
    func knownClientApprovesAtOnce() async throws {
        let gated = await makeGated(needsPlan: true)
        defer { gated.rig.cleanUp() }
        let repository = try #require(gated.rig.vault.repository)
        try await repository.save(Client(name: "Ana Costa", phoneE164: "+5511981234410", createdAt: TestClock.now))
        await gated.model.loadAsync()
        #expect(!gated.model.needsPlan)
        gated.model.approve()
        #expect(await Wait.untilMain { gated.model.phase == .accepted })
    }

    @Test("Offline, the answer waits in the queue and reaches the server when the network is back")
    func offlineReplay() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.unreachable)
        model.approve()
        #expect(await Wait.untilMain { model.isWaitingForNetwork })
        #expect(model.phase == .sending)
        #expect(rig.queue.pending.count == 1)

        await rig.repository.setWriteFailure(nil)
        rig.queue.flush()
        #expect(await Wait.untilMain { model.phase == .accepted })
        #expect(rig.queue.pending.isEmpty && !model.isWaitingForNetwork)
    }

    @Test("A refused answer is reported and the request can be answered again")
    func refused() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        await rig.repository.setWriteFailure(.rejected)
        model.approve()
        #expect(await Wait.untilMain { model.errorMessage != nil })
        #expect(model.phase == .open)
    }

    @Test("S5: an answer refused because her other device declined first shows that answer and says so")
    func answeredOnAnotherDevice() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        var declined = try #require(model.booking)
        declined.status = .declined
        declined.pendingReason = nil
        declined.updatedAt = TestClock.now
        await rig.repository.replace(declined)
        await rig.repository.setWriteFailure(.rejected)
        model.approve()
        #expect(await Wait.untilMain { model.phase == .declined })
        #expect(model.answeredElsewhere)
        #expect(model.errorMessage == nil, "not the old \"could not be read\" line")
    }

    @Test("An unknown booking is missing once the first sync is done")
    func missing() async {
        let rig = InboxRig(repository: FakeInboxRepository())
        defer { rig.cleanUp() }
        let model = BookingRequestViewModel(bookingID: "nope", sync: rig.sync, vault: rig.vault)
        #expect(model.phase == .loading)
        await rig.start()
        #expect(model.phase == .missing)
    }

    @Test("Her client with the same phone opens the no-show history")
    func historyClient() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        let client = Client(name: "Ana Costa", phoneE164: "+5511981234410", createdAt: TestClock.now)
        let repository = try #require(rig.vault.repository)
        try await repository.save(client)
        await model.loadAsync()
        #expect(model.historyClientID == client.id)
    }

    @Test("Starting the count from zero also resets it on this iPhone, so both sides agree (JOURNEY-10)")
    func resetReachesThisIPhone() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        let client = Client(name: "Ana Costa", phoneE164: "+5511981234410", createdAt: TestClock.now)
        let repository = try #require(rig.vault.repository)
        try await repository.save(client)
        await model.loadAsync()
        model.resetsCount = true
        model.approve()
        #expect(await Wait.untilMain { model.phase == .accepted })
        let clientID = client.id
        #expect(await Wait.until {
            (try? await repository.client(id: clientID))??.noShowCountResetAt != nil
        })
    }

    @Test("An unverified request shows the badge instead of a guessed reason, and approving works as usual")
    func unverifiedRequest() async {
        var booking = makeIncomingBooking(reason: nil)
        booking.verification = "whatsapp"
        booking.reference = "K7M2P"
        let (model, rig) = await makeModel(booking)
        defer { rig.cleanUp() }
        #expect(model.unverifiedBadge?.reference == "K7M2P")
        #expect(!model.showsReason)
        model.approve()
        #expect(await Wait.untilMain { model.phase == .accepted })
        #expect(await rig.repository.writes == ["respondBookingRequest:bk-1:true"])
    }

    @Test("A verified request has no badge and keeps its reason")
    func verifiedRequest() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        #expect(model.unverifiedBadge == nil)
        #expect(model.showsReason)
    }

    // MARK: - A30 (D237)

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
