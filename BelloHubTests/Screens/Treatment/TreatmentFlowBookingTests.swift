//
//  TreatmentFlowBookingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("TreatmentFlowViewModel: the booking on the Saved step")
@MainActor
struct TreatmentFlowBookingTests {
    @Test("Finalizing a record of a past visit still booked offers to mark the booking completed, never by itself")
    func offersToCompleteBooking() async throws {
        let appointment = makeAppointment(clientID: UUID(), daysFromNow: -1, status: .booked)
        let world = try await TreatmentFlowWorld.make(
            request: { TreatmentFlowRequest(clientID: $0, appointmentID: appointment.id) }, withAppointments: true,
            seed: { repository, client in
                var owned = appointment
                owned.clientID = client.id
                try await repository.save(owned)
            }
        )
        #expect(!world.model.offersToCompleteBooking, "nothing to offer before the record is finalized")
        world.model.set("Calm session.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        #expect(world.model.offersToCompleteBooking)
        #expect(try await world.repository.appointment(id: appointment.id)?.status == .booked)

        await world.model.completeBookingAsync()

        #expect(try await world.repository.appointment(id: appointment.id)?.status == .completed)
        #expect(world.model.bookingCompletion == .done && !world.model.offersToCompleteBooking)
    }

    @Test("A visit form with no booking, or one already completed, offers nothing")
    func noBookingOffer() async throws {
        let done = makeAppointment(clientID: UUID(), daysFromNow: -1, status: .completed)
        let world = try await TreatmentFlowWorld.make(
            request: { TreatmentFlowRequest(clientID: $0, appointmentID: done.id) }, withAppointments: true,
            seed: { repository, client in
                var owned = done
                owned.clientID = client.id
                try await repository.save(owned)
            }
        )
        world.model.set("Calm session.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        #expect(!world.model.offersToCompleteBooking)
    }
}
