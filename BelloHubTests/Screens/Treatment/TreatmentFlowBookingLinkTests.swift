//
//  TreatmentFlowBookingLinkTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("TreatmentFlowViewModel: linking a visit to today's booking")
@MainActor
struct TreatmentFlowBookingLinkTests {
    private func world(bookings hours: [Int]) async throws -> (TreatmentFlowWorld, [Appointment]) {
        var made: [Appointment] = []
        let world = try await TreatmentFlowWorld.make(seed: { repository, client in
            for hour in hours {
                let booking = makeAppointment(clientID: client.id, daysFromNow: 0, hour: hour, status: .booked)
                try await repository.save(booking)
                made.append(booking)
            }
        })
        return (world, made)
    }

    @Test("A visit opened from the profile links itself to the one booking of now, and the record keeps it")
    func linksTheOneBooking() async throws {
        let (world, bookings) = try await world(bookings: [11, 18])
        #expect(world.model.bookingAutoLinked && world.model.appointment?.id == bookings[0].id)
        world.model.set("Calm session.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        #expect(world.model.savedRecord?.appointmentID == bookings[0].id)
    }

    @Test("Not this booking leaves the visit without one")
    func unlink() async throws {
        let (world, _) = try await world(bookings: [11])
        world.model.chooseBooking(nil)
        world.model.set("Walk-in.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        #expect(world.model.savedRecord?.appointmentID == nil && !world.model.bookingAutoLinked)
    }

    @Test("Two bookings that fit are asked, and her answer is the link")
    func asksWhenSeveral() async throws {
        let (world, bookings) = try await world(bookings: [10, 11])
        #expect(world.model.appointment == nil && world.model.bookingChoices.map(\.id) == bookings.map(\.id))
        world.model.chooseBooking(bookings[1])
        #expect(world.model.bookingChoices.isEmpty && world.model.appointment?.id == bookings[1].id)
        world.model.set("Second visit.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        #expect(world.model.savedRecord?.appointmentID == bookings[1].id)
    }

    private let mine = makeService(name: "Peel")
    private let booked = makeService(name: "Glow Facial")

    /// A visit opened on a service of hers, with a booking of now for another one.
    private func otherServiceWorld() async throws -> TreatmentFlowWorld {
        try await TreatmentFlowWorld.make(
            request: { TreatmentFlowRequest(clientID: $0, serviceID: mine.id) },
            seed: { repository, client in
                try await repository.save(mine)
                try await repository.save(booked)
                var booking = makeAppointment(
                    clientID: client.id, daysFromNow: 0, status: .booked, serviceID: booked.id, serviceName: booked.name
                )
                booking.addOns = [AppointmentAddOn(addOnID: UUID(), name: "LED mask", minutes: 10)]
                try await repository.save(booking)
            }
        )
    }

    @Test("The booking brings its own service and add-ons, and the line says which one it took the place of")
    func bookingsServiceWins() async throws {
        let world = try await otherServiceWorld()
        #expect(world.model.service?.id == booked.id && world.model.replacedService?.id == mine.id)
        #expect(world.model.serviceSubtitle.contains("Peel") && world.model.canPickService)
        world.model.set("Calm session.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        let saved = try #require(world.model.savedRecord)
        #expect(saved.serviceID == booked.id && saved.serviceName == "Glow Facial" && saved.addOns == ["LED mask"])
    }

    @Test("Without the booking her own service is back, and nothing of the booking is kept")
    func herServiceComesBack() async throws {
        let world = try await otherServiceWorld()
        world.model.chooseBooking(nil)
        #expect(world.model.service?.id == mine.id && world.model.replacedService == nil)
        #expect(!world.model.serviceSubtitle.contains("Peel"))
        world.model.set("Walk-in.", for: TreatmentFormField.notesKey)
        await world.model.finalize()
        let saved = try #require(world.model.savedRecord)
        #expect(saved.serviceID == mine.id && saved.addOns == nil)
    }

    @Test("No booking around now: nothing is linked or asked")
    func nothingAround() async throws {
        let (world, _) = try await world(bookings: [18])
        #expect(world.model.appointment == nil && world.model.bookingChoices.isEmpty)
    }
}
