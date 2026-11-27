//
//  IncidentEditTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D70: a reaction note can be changed for 24 hours after saving; JOURNEY-14: its Follow up switch moves the reminder.
@MainActor
@Suite("Incident edit and follow-up reminder", .serialized)
struct IncidentEditTests {
    @MainActor
    private final class Reminders {
        var set: [UUID] = []
        var canceled: [UUID] = []
    }

    private func makeIncident(clientID: UUID, followUp: Bool = true) -> Incident {
        Incident(
            id: UUID(), clientID: clientID, recordID: nil, occurredAt: TestClock.now, severity: .mild,
            lockedAt: RecordLockPolicy.lockedAt(createdAt: TestClock.now), needsFollowUp: followUp,
            symptoms: "Redness", area: "Cheeks", actionTaken: nil, followUp: nil
        )
    }

    private func model(
        _ world: ClientsWorld, client: Client, incident: Incident, reminders: Reminders = Reminders(),
        now: Date = TestClock.now
    ) -> IncidentDetailViewModel {
        IncidentDetailViewModel(
            clientID: client.id, incidentID: incident.id, vault: world.vault,
            remind: { client, _ in reminders.set.append(client) }, cancelReminder: { reminders.canceled.append($0) },
            now: { now }
        )
    }

    @Test("The rules: open until the lock, \"what happened\" cannot be emptied, empty fields become none")
    func rules() throws {
        let incident = makeIncident(clientID: UUID())
        #expect(IncidentEditRules.canEdit(incident, now: TestClock.now.addingTimeInterval(23 * 3600)))
        #expect(!IncidentEditRules.canEdit(incident, now: incident.lockedAt))

        var draft = IncidentEditRules.draft(from: incident)
        #expect(draft == .init(what: "Redness", area: "Cheeks", did: "", severity: .mild))
        draft.what = "  "
        #expect(!IncidentEditRules.canSave(draft) && IncidentEditRules.edited(incident, with: draft) == nil)
        draft = .init(what: " Redness, itching ", area: "", did: "Cold compress", severity: .moderate)
        let edited = try #require(IncidentEditRules.edited(incident, with: draft))
        #expect(edited.symptoms == "Redness, itching" && edited.area == nil)
        #expect(edited.actionTaken == "Cold compress" && edited.severity == .moderate)
        #expect(edited.lockedAt == incident.lockedAt && edited.needsFollowUp == true)
    }

    @Test("Within 24 hours she changes the note and it is saved as changed")
    func editsWithinTheDay() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let incident = makeIncident(clientID: client.id)
        try await world.repository.save(incident)
        let model = model(world, client: client, incident: incident)
        await model.loadAsync()
        #expect(model.canEdit)

        model.startEditing()
        model.editDraft?.what = "Redness and swelling"
        await model.saveEditAsync()

        #expect(!model.isEditing && model.saveErrorMessage == nil)
        let stored = try #require(try await world.repository.incidents(for: client.id).first)
        #expect(stored.symptoms == "Redness and swelling")
    }

    @Test("After 24 hours there is no Edit: the note stays as written")
    func lockedAfterTheDay() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let incident = makeIncident(clientID: client.id)
        try await world.repository.save(incident)
        let model = model(world, client: client, incident: incident, now: TestClock.now.addingTimeInterval(25 * 3600))
        await model.loadAsync()

        #expect(!model.canEdit)
        model.startEditing()
        #expect(!model.isEditing)
    }

    @Test("Follow up off takes the reminder back unless another note still asks; on sets it again")
    func switchMovesTheReminder() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let first = makeIncident(clientID: client.id)
        let second = makeIncident(clientID: client.id)
        try await world.repository.save(first)
        try await world.repository.save(second)
        let reminders = Reminders()
        let firstModel = model(world, client: client, incident: first, reminders: reminders)
        await firstModel.loadAsync()

        await firstModel.setFollowUpAsync(false)
        #expect(reminders.canceled.isEmpty, "the other note still asks for a follow-up")

        let secondModel = model(world, client: client, incident: second, reminders: reminders)
        await secondModel.loadAsync()
        await secondModel.setFollowUpAsync(false)
        #expect(reminders.canceled == [client.id])

        await secondModel.setFollowUpAsync(true)
        #expect(reminders.set == [client.id])
    }

    // MARK: - Toasts (toasts.md 2.1, W59 and W60)

    @Test("A changed note says Note saved; the follow-up switch is said to VoiceOver")
    func toasts() async throws {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let incident = makeIncident(clientID: client.id)
        try await world.repository.save(incident)
        let toasts = ToastRig()
        let model = IncidentDetailViewModel(
            clientID: client.id, incidentID: incident.id, vault: world.vault, toasts: toasts.service,
            now: { TestClock.now }
        )
        await model.loadAsync()

        model.startEditing()
        model.editDraft?.what = "Redness and itching"
        await model.saveEditAsync()
        #expect(toasts.message == "Note saved")

        await model.setFollowUpAsync(false)
        #expect(toasts.announcer.lines.last == "Follow-up off")
    }
}
