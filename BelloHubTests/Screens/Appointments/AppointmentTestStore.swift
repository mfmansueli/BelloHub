//
//  AppointmentTestStore.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// The services an appointment-slice ViewModel needs, over an in-memory vault, with the phone and the health form
/// catalog faked at the boundary. One client ("Beatriz") is saved; tests add the visits they need with `save`.
@MainActor
struct AppointmentTestStore {
    let now: Date
    let repository: InMemoryClientRecordRepository
    let vault: VaultService
    let profile: ProfileService
    let setup: BookingSetupService
    let appointments: AppointmentService
    let messages: MessageService
    let sender: FakeMessageSender
    /// The inbox server behind `links`: mints the client's own link (`FakeInboxRepository`).
    let inbox: FakeInboxRepository
    let links: ClientLinkService
    let client: Client

    init(now: Date = TestClock.now) async {
        self.now = now
        repository = InMemoryClientRecordRepository(clock: { now })
        vault = VaultService(repository: repository)
        profile = ProfileService(vault: vault)
        setup = BookingSetupService(vault: vault, now: { now })
        appointments = AppointmentService(repository: repository)
        sender = FakeMessageSender()
        messages = MessageService(repository: repository, sender: sender)
        inbox = FakeInboxRepository()
        links = ClientLinkService(repository: inbox, now: { now })
        client = Client(name: "Beatriz Lima", phoneE164: "+5511970001111", createdAt: now.addingTimeInterval(-86_400))
        _ = try? await repository.save(client)
    }

    /// Saves a one-hour visit of Beatriz that starts `hoursFromNow` hours from `now` (negative: already started).
    @discardableResult
    func save(
        hoursFromNow: Double, status: AppointmentStatus = .booked, serviceName: String = "Facial",
        clientID: UUID? = nil, forgiven: Bool = false, bookingID: String? = nil, atClientHome: Bool? = nil
    ) async -> Appointment {
        let start = now.addingTimeInterval(hoursFromNow * 3600)
        var visit = Appointment(
            clientID: clientID ?? client.id, serviceName: serviceName, startsAt: start,
            endsAt: start.addingTimeInterval(3600), totalMinutes: 60, status: status, noShowForgiven: forgiven,
            createdAt: start.addingTimeInterval(-86_400)
        )
        if let bookingID {
            visit.bookingID = bookingID
            visit.origin = .bookingLink
        }
        visit.atClientHome = atClientHome
        await repository.save(visit)
        return visit
    }

    func visit(_ id: UUID) async throws -> Appointment? {
        try await appointments.appointment(id: id)
    }
}
