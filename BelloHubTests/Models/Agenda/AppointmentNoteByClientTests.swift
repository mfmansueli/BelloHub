//
//  AppointmentNoteByClientTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D278 (client-and-visit decision 8): a note the client wrote on the booking page reads "written by the client"; a
/// visit stored before the flag reads as hers, and the flag is sealed with the note.
@Suite("Appointment note by the client")
struct AppointmentNoteByClientTests {
    private func makeAppointment(note: String?, byClient: Bool?) -> Appointment {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        return Appointment(
            clientID: UUID(), serviceName: "Facial", startsAt: start, endsAt: start.addingTimeInterval(3_600),
            createdAt: start, privateNote: note, noteByClient: byClient
        )
    }

    @Test("Only a note that is there and came from the client reads as hers")
    func readsAsClients() {
        #expect(makeAppointment(note: "Questions about the peel", byClient: true).isNoteByClient)
        #expect(!makeAppointment(note: "Questions about the peel", byClient: nil).isNoteByClient)
        #expect(!makeAppointment(note: nil, byClient: true).isNoteByClient)
    }

    @Test("A visit stored before the flag decodes as her own note")
    func decodesWithoutTheFlag() throws {
        var json = try JSONSerialization.jsonObject(
            with: JSONEncoder().encode(makeAppointment(note: "Hers", byClient: true))
        ) as? [String: Any] ?? [:]
        json.removeValue(forKey: "noteByClient")
        let decoded = try JSONDecoder().decode(Appointment.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(decoded.noteByClient == nil)
        #expect(!decoded.isNoteByClient)
    }

    @Test("The flag is sealed with the note")
    func sealed() {
        #expect(Appointment.sensitiveKeys.contains("noteByClient"))
    }
}
