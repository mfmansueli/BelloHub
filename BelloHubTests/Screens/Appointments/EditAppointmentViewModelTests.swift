//
//  EditAppointmentViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("EditAppointmentViewModel")
@MainActor
struct EditAppointmentViewModelTests {
    private func makeModel(_ store: AppointmentTestStore, visitID: UUID) -> EditAppointmentViewModel {
        EditAppointmentViewModel(
            appointmentID: visitID, appointments: store.appointments, vault: store.vault,
            now: { [now = store.now] in now }
        )
    }

    @Test("Her private note and a new service are saved on a booked visit")
    func savesNoteAndService() async throws {
        let store = await AppointmentTestStore()
        let service = Service(name: "Deep Cleansing", durationMinutes: 90)
        await store.repository.save(service)
        let visit = await store.save(hoursFromNow: 24)
        let model = makeModel(store, visitID: visit.id)
        await model.loadAsync()
        #expect(model.phase == .editing && !model.canSave, "nothing changed yet")

        model.note = "Bring the serum"
        model.serviceID = service.id
        #expect(await model.saveAsync())

        let stored = try #require(try await store.visit(visit.id))
        #expect(stored.privateNote == "Bring the serum")
        #expect(stored.serviceName == "Deep Cleansing" && stored.totalMinutes == 90)
        #expect(model.didSave)
    }

    @Test("A link visit can change its service (WORK-07), and its note is saved on the iPhone only")
    func linkVisitNoteOnly() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: 24, bookingID: "b1")
        let model = makeModel(store, visitID: visit.id)
        await model.loadAsync()

        model.note = "Prefers the quiet room"
        #expect(model.canChangeService)
        #expect(await model.saveAsync())

        let stored = try #require(try await store.visit(visit.id))
        #expect(stored.privateNote == "Prefers the quiet room")
        #expect(LinkVisitChange.change(from: visit, to: stored) == nil, "the booking site hears nothing of the note")
    }

    @Test("A longer service that runs into the next visit is said and cannot be saved")
    func overlapBlocksSave() async throws {
        let store = await AppointmentTestStore()
        let service = Service(name: "Deep Cleansing", durationMinutes: 120)
        await store.repository.save(service)
        let visit = await store.save(hoursFromNow: 24)
        await store.save(hoursFromNow: 25.5)
        let model = makeModel(store, visitID: visit.id)
        await model.loadAsync()

        model.serviceID = service.id

        #expect(model.overlaps.count == 1 && !model.canSave)
    }

    @Test("A completed visit opens as closed")
    func closedVisit() async {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: -3, status: .completed)
        let model = makeModel(store, visitID: visit.id)

        await model.loadAsync()

        #expect(model.phase == .closed && !model.canSave)
    }
}
