//
//  ClientMessageHealthFormTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D62-6: "Send health form" from the client and the appointment carries the client's own link on the form, and says
/// so honestly when no link can be made (never her booking page instead).
@Suite("Send health form")
@MainActor
struct ClientMessageHealthFormTests {
    private func makeModel(
        world: CalendarWorld, appointmentID: UUID?, links: ClientLinkService?
    ) -> ClientMessageViewModel {
        ClientMessageViewModel(
            request: ClientMessageRequest(clientID: world.ana.id, kind: .healthForm(appointmentID: appointmentID)),
            appointments: world.appointments, vault: world.vault, profile: world.profile, setup: world.bookingSetup,
            messages: MessageService(vault: world.vault, sender: FakeMessageSender()), links: links,
            now: { TestClock.now }
        )
    }

    @Test("A visit from the booking page carries the client's own link opened on the form")
    func carriesTheFormLink() async throws {
        let world = try await CalendarWorld.make()
        var visit = makeVisit(clientID: world.ana.id, start: TestClock.now.addingTimeInterval(86_400))
        visit.bookingID = "bk-7"
        try await world.appointments.book(visit)
        let links = ClientLinkService(repository: FakeInboxRepository(), now: { TestClock.now })
        let model = makeModel(world: world, appointmentID: visit.id, links: links)

        await model.loadAsync()

        #expect(!model.hasNoFormLink && model.canOpen)
        #expect(model.draft.contains("Hi Ana") && model.draft.contains("health form"))
        #expect(model.draft.contains("/m/") && model.draft.hasSuffix("/form"))
        #expect(model.request.logTemplate == "healthForm")
    }

    @Test("Without a visit from the booking page there is no link: the sheet says so and sends nothing")
    func noLinkSaysSo() async throws {
        let world = try await CalendarWorld.make()
        let start = TestClock.now.addingTimeInterval(86_400)
        try await world.appointments.book(makeVisit(clientID: world.ana.id, start: start))
        let links = ClientLinkService(repository: FakeInboxRepository(), now: { TestClock.now })
        let model = makeModel(world: world, appointmentID: nil, links: links)

        await model.loadAsync()

        #expect(model.hasNoFormLink && model.draft.isEmpty && !model.canOpen)
        #expect(model.client?.name == "Ana Costa")
    }

    @Test("The service's before-and-after photo reminder reaches the checklist only when she switched it on (WORK-17)")
    func photoReminder() {
        let client = makeClient()
        let start = TestClock.now.addingTimeInterval(86_400)
        let visit = Appointment(
            clientID: client.id, serviceName: "Facial", startsAt: start, endsAt: start.addingTimeInterval(3600),
            createdAt: TestClock.days(-1)
        )
        func checklist(_ service: Service?) -> PreVisitChecklist {
            PreVisitChecklist.make(
                PreVisitChecklist.Input(client: client, appointment: visit, service: service), now: TestClock.now,
                calendar: TestClock.calendar()
            )
        }
        #expect(checklist(Service(name: "Facial", durationMinutes: 60, remindBeforeAfterPhotos: true)).remindsPhotos)
        #expect(!checklist(Service(name: "Facial", durationMinutes: 60)).remindsPhotos)
        #expect(!checklist(nil).remindsPhotos)
    }

    @Test("Send health form shows on a visit ahead with no form, or one due for review; never on a closed visit")
    func offeredWhenNoForm() {
        let client = makeClient()
        let start = TestClock.now.addingTimeInterval(86_400)
        var visit = Appointment(
            clientID: client.id, serviceName: "Facial", startsAt: start, endsAt: start.addingTimeInterval(3600),
            createdAt: TestClock.days(-1)
        )
        let empty = PreVisitChecklist.make(
            PreVisitChecklist.Input(client: client, appointment: visit), now: TestClock.now,
            calendar: TestClock.calendar()
        )
        #expect(HealthFormRequestRule.offers(checklist: empty, appointment: visit, now: TestClock.now))
        #expect(!HealthFormRequestRule.offers(
            checklist: empty, appointment: visit, now: start.addingTimeInterval(7200)
        ), "a visit that has ended")
        visit.status = .cancelled
        #expect(!HealthFormRequestRule.offers(checklist: empty, appointment: visit, now: TestClock.now))
    }
}
