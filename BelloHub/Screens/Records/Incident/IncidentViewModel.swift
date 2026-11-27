//
//  IncidentViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of 4.9 Incident: a clear, neutral note of a reaction, saved to the client's record in the
/// vault. It locks like a record 24 hours after it is made. Nothing leaves the phone.
@MainActor
@Observable
final class IncidentViewModel {
    enum Phase: Equatable {
        case loading
        case missing
        case failed(String)
        case form
        case saved
    }

    let clientID: UUID
    private(set) var phase: Phase = .loading
    private(set) var client: Client?
    /// The visits she can tie the note to, newest first.
    private(set) var visits: [TreatmentRecord] = []
    var draft = IncidentDraft()
    private(set) var isWorking = false
    private(set) var saveErrorMessage: String?

    private let appointmentID: UUID?
    /// The visit she came from, when she opened the note from a visit's details.
    private let recordID: UUID?
    /// Started from a client's check-in (FT-10): the client's words in the notes, dated when the client sent it.
    private let prefill: IncidentPrefill?
    private let vault: VaultService
    private let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID
    private let resolve: (LocalizedStringResource) -> String
    /// "Follow up with the client" on: the reminder tomorrow morning (`NotificationService.remindToCheckIn`), nil when
    /// notifications are off. The flag on the note is kept either way, so the record still shows it (WORK-03).
    private let remind: (@MainActor (UUID, UUID) async -> Void)?

    init(
        clientID: UUID, appointmentID: UUID?, recordID: UUID? = nil, prefill: IncidentPrefill? = nil,
        vault: VaultService,
        remind: (@MainActor (UUID, UUID) async -> Void)? = nil,
        now: @escaping @Sendable () -> Date = { Date() },
        makeID: @escaping @Sendable () -> UUID = { UUID() },
        resolve: @escaping (LocalizedStringResource) -> String = { String(interface: $0) }
    ) {
        self.clientID = clientID
        self.appointmentID = appointmentID
        self.recordID = recordID
        self.prefill = prefill
        self.vault = vault
        self.now = now
        self.makeID = makeID
        self.resolve = resolve
        self.remind = remind
    }

    /// Switching on "Follow up" rings tomorrow morning; without notifications it only marks the note.
    var remindsTomorrow: Bool { remind != nil }

    // MARK: - Derived

    var canSave: Bool { IncidentRules.canSave(draft) && !isWorking }

    // MARK: - Actions

    /// "Book a check visit": a reaction check for the service of the visit the note is tied to. New appointment
    /// links the check to her last visit before it by itself (`AppointmentBuilder.visitToCheck`).
    var checkVisitPrefill: NewAppointmentPrefill {
        NewAppointmentPrefill(
            serviceID: visits.first { $0.id == draft.recordID }?.serviceID, visitType: .reactionCheck
        )
    }

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard let repository = vault.repository else {
            phase = .failed(String(interface: LocalizedStringResource("incident.error.load")))
            return
        }
        do {
            guard let loaded = try await repository.client(id: clientID) else {
                phase = .missing
                return
            }
            client = loaded
            visits = try await repository.records(for: clientID)
                .sorted { ($0.performedAt ?? $0.createdAt) > ($1.performedAt ?? $1.createdAt) }
            if phase == .loading || isFailure {
                // The visit she came from is already chosen; she can change it or clear it.
                draft.recordID = visits.first { $0.id == recordID }?.id
                    ?? visits.first { appointmentID != nil && $0.appointmentID == appointmentID }?.id
                if let prefill, draft.notes.isEmpty { draft.notes = prefill.notes }
                phase = .form
            }
        } catch {
            phase = .failed(String(interface: LocalizedStringResource("incident.error.load")))
        }
    }

    func toggle(_ symptom: IncidentSymptom) {
        if draft.symptoms.contains(symptom) { draft.symptoms.remove(symptom) } else { draft.symptoms.insert(symptom) }
    }

    func toggle(_ action: IncidentAction) {
        if draft.actions.contains(action) { draft.actions.remove(action) } else { draft.actions.insert(action) }
    }

    func save() {
        Task { await saveAsync() }
    }

    func saveAsync() async {
        guard canSave else { return }
        // A vault that is not open used to make Save do nothing at all (W58): say it where she is.
        guard let repository = vault.repository else {
            saveErrorMessage = String(interface: LocalizedStringResource("incident.error.save"))
            return
        }
        isWorking = true
        defer { isWorking = false }
        var incident = IncidentRules.incident(
            from: draft, clientID: clientID, id: makeID(), now: now(), resolve: resolve
        )
        // From a check-in it happened when the client said so; it still locks 24 hours after she wrote it.
        if let prefill { incident.occurredAt = min(prefill.occurredAt, incident.occurredAt) }
        do {
            try await repository.save(incident)
            saveErrorMessage = nil
            phase = .saved
            if incident.needsFollowUp { await remind?(clientID, incident.id) }
        } catch {
            saveErrorMessage = String(interface: LocalizedStringResource("incident.error.save"))
        }
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Private

    private var isFailure: Bool {
        if case .failed = phase { return true }
        return false
    }
}
