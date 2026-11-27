//
//  IncidentFollowUpTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// WORK-03: "Follow up with the client" rings tomorrow when notifications are allowed, stays on the note either way,
/// and a saved note opens with a switch she turns off once she has checked in, also after the note's lock.
@MainActor
@Suite("Incident follow-up", .serialized)
struct IncidentFollowUpTests {
    @MainActor
    private final class Reminders {
        var clients: [UUID] = []
        var notes: [UUID] = []
    }

    private func saveIncident(
        model: IncidentViewModel
    ) async {
        await model.loadAsync()
        model.toggle(.redness)
        model.draft.severity = .mild
        await model.saveAsync()
    }

    @Test("Follow up on: the note keeps the flag and the reminder is asked for this client")
    func remindsTomorrow() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let reminders = Reminders()
        let model = IncidentViewModel(
            clientID: client.id, appointmentID: nil, vault: world.vault,
            remind: { client, note in reminders.clients.append(client); reminders.notes.append(note) },
            now: { TestClock.now },
            resolve: { $0.resolved(in: Locale(identifier: "en")) }
        )
        #expect(model.remindsTomorrow)
        await saveIncident(model: model)

        #expect(model.phase == .saved)
        #expect(reminders.clients == [client.id])
        let saved = try #require(try await world.repository.incidents(for: client.id).first)
        #expect(saved.needsFollowUp)
        #expect(reminders.notes == [saved.id], "the reminder opens this note (JOURNEY-14)")
    }

    @Test("Follow up off: no reminder; without notifications the flag alone is kept")
    func noReminder() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let reminders = Reminders()
        let off = IncidentViewModel(
            clientID: client.id, appointmentID: nil, vault: world.vault,
            remind: { client, note in reminders.clients.append(client); reminders.notes.append(note) },
            now: { TestClock.now },
            resolve: { $0.resolved(in: Locale(identifier: "en")) }
        )
        off.draft.followUp = false
        await saveIncident(model: off)
        #expect(reminders.clients.isEmpty)

        let noAlerts = IncidentViewModel(
            clientID: client.id, appointmentID: nil, vault: world.vault, now: { TestClock.now },
            resolve: { $0.resolved(in: Locale(identifier: "en")) }
        )
        #expect(!noAlerts.remindsTomorrow)
        await saveIncident(model: noAlerts)
        #expect(try await world.repository.incidents(for: client.id).contains { $0.needsFollowUp })
    }

    @Test("A saved note opens with its visit, and the switch goes off after the lock without changing the note")
    func opensAndSwitchesOff() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        var record = makeRecord()
        record.clientID = client.id
        try await world.repository.save(record)
        let incident = Incident(
            id: UUID(), clientID: client.id, recordID: record.id, occurredAt: TestClock.days(-3), severity: .mild,
            lockedAt: TestClock.days(-2), needsFollowUp: true, symptoms: "Redness", area: "Cheeks",
            actionTaken: "Cold compress", followUp: nil
        )
        try await world.repository.save(incident)

        let model = IncidentDetailViewModel(clientID: client.id, incidentID: incident.id, vault: world.vault)
        await model.loadAsync()
        #expect(model.phase == .loaded && model.visit?.id == record.id && model.firstName == "Ana")
        let prefill = NewAppointmentPrefill(serviceID: record.serviceID, visitType: .reactionCheck)
        #expect(model.checkVisitPrefill == prefill)

        await model.setFollowUpAsync(false)
        #expect(model.incident?.needsFollowUp == false && model.saveErrorMessage == nil)
        let stored = try #require(try await world.repository.incidents(for: client.id).first)
        #expect(!stored.needsFollowUp)
        #expect(stored.symptoms == "Redness" && stored.lockedAt == incident.lockedAt)
    }

    @Test("A note that no longer exists says so")
    func missing() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let model = IncidentDetailViewModel(clientID: client.id, incidentID: UUID(), vault: world.vault)
        await model.loadAsync()
        #expect(model.phase == .missing)
    }
}
