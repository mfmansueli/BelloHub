//
//  ServiceOptionPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D183: a visit's options travel to the server with her own visits and come back with link bookings.
@Suite("ServiceOptionPayload")
struct ServiceOptionPayloadTests {
    private let underarm = AppointmentServiceOption(optionID: UUID(), name: "Underarm", minutes: 10, priceAmount: 40)
    private let upperLip = AppointmentServiceOption(optionID: UUID(), name: "Upper lip", minutes: 15, priceAmount: 60)

    private func makeVisit(options: [AppointmentServiceOption]?, serviceMinutes: Int = 25) -> Appointment {
        Appointment(
            clientID: UUID(), serviceID: UUID(), serviceName: "Laser: Underarm + Upper lip", startsAt: friday("10:00"),
            endsAt: friday("10:25"), bookingID: "bk-1", serviceOptions: options, serviceMinutes: serviceMinutes,
            createdAt: TestClock.now
        )
    }

    @Test("Options that add up to the service minutes are sent; none, or ones that do not add up, are not")
    func payloads() {
        #expect(ServiceOptionPayload.payloads(of: makeVisit(options: [underarm, upperLip]), serviceMinutes: 25)?
            .map(\.name) == ["Underarm", "Upper lip"])
        #expect(ServiceOptionPayload.payloads(of: makeVisit(options: [underarm]), serviceMinutes: 25) == nil)
        #expect(ServiceOptionPayload.payloads(of: makeVisit(options: nil), serviceMinutes: 25) == nil)
        let short = AppointmentServiceOption(optionID: UUID(), name: "Dot", minutes: 4)
        #expect(ServiceOptionPayload.payloads(of: makeVisit(options: [short], serviceMinutes: 4), serviceMinutes: 4)
            == nil)
    }

    @Test("Her own visit with options registers them, in the server's schema")
    func registration() throws {
        let payload = ManualBookingRegistration(
            appointment: makeVisit(options: [underarm, upperLip]), timeZoneID: "America/Sao_Paulo",
            client: .init(name: "Ana", phone: "+5511999999999")
        )
        #expect(payload.serviceOptions?.first == ServiceOptionPayload(underarm))
        let body = try CallableJSON.encoder.encode(payload)
        for problem in try ServerContract.violations(of: body, for: "registerManualBooking") {
            Issue.record(Comment(rawValue: problem))
        }
    }

    @Test("A changed link visit sends its options, in the server's schema")
    func change() throws {
        let change = try #require(BookingServiceChange(appointment: makeVisit(options: [underarm, upperLip])))
        #expect(change.serviceOptions?.count == 2)
        let body = try CallableJSON.encoder.encode(change)
        for problem in try ServerContract.violations(of: body, for: "updateBookingByOwner") {
            Issue.record(Comment(rawValue: problem))
        }
    }

    @Test("A link booking's options become the visit's copy; a booking without them has none")
    func imported() {
        let booking = IncomingBooking(
            id: "bk-1", status: .confirmed, serviceId: UUID().uuidString.lowercased(),
            serviceName: "Laser: Underarm", durationMinutes: 10,
            serviceOptions: [
                ServiceOptionPayload(underarm), ServiceOptionPayload(id: "not-a-uuid", name: "x", minutes: 5)
            ],
            startsAt: friday("10:00"), endsAt: friday("10:10"), timeZoneID: "America/Sao_Paulo",
            client: .init(name: "Ana", phone: "+5511999999999", email: nil, locale: nil), createdAt: TestClock.now
        )
        #expect(booking.importedOptions == [underarm])
        var plain = booking
        plain.serviceOptions = nil
        #expect(plain.importedOptions == nil)
    }
}
