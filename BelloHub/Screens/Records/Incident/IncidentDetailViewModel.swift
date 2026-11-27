//
//  IncidentDetailViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of a saved incident opened from the record (WORK-03): the note as she wrote it, the visit it
/// belongs to, and its "Follow up with the client" switch, which she turns off once she has checked in. For 24 hours
/// after saving the note can be changed (D70, `IncidentEditRules`); after that it is read only. The switch also moves
/// the check-in reminder (JOURNEY-14): off cancels it when no other note of the client still asks for a follow-up, on
/// sets it for tomorrow morning. It reads and writes the vault only; nothing leaves the phone.
@MainActor
@Observable
final class IncidentDetailViewModel {
    enum Phase: Equatable {
        case loading
        case missing
        case failed(String)
        case loaded
    }

    let clientID: UUID
    let incidentID: UUID
    private(set) var phase: Phase = .loading
    private(set) var incident: Incident?
    private(set) var client: Client?
    /// The visit the note is tied to, when there is one and it still exists.
    private(set) var visit: TreatmentRecord?
    private(set) var saveErrorMessage: String?
    /// The edit form while she changes the note (D70); nil while reading.
    var editDraft: IncidentEditRules.Draft?
    private(set) var isSaving = false

    private let vault: VaultService
    private let remind: (@MainActor (UUID, UUID) async -> Void)?
    private let cancelReminder: (@MainActor (UUID) async -> Void)?
    private let toasts: ToastService?
    private let now: @Sendable () -> Date

    init(
        clientID: UUID, incidentID: UUID, vault: VaultService,
        remind: (@MainActor (UUID, UUID) async -> Void)? = nil,
        cancelReminder: (@MainActor (UUID) async -> Void)? = nil,
        toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.clientID = clientID
        self.incidentID = incidentID
        self.vault = vault
        self.remind = remind
        self.cancelReminder = cancelReminder
        self.toasts = toasts
        self.now = now
    }

    // MARK: - Derived

    var firstName: String { client?.firstName ?? "" }

    /// "Book a check visit": a reaction check for the service of the visit the note is tied to.
    var checkVisitPrefill: NewAppointmentPrefill {
        NewAppointmentPrefill(serviceID: visit?.serviceID, visitType: .reactionCheck)
    }

    /// The note can still be changed (D70).
    var canEdit: Bool {
        incident.map { IncidentEditRules.canEdit($0, now: now()) } ?? false
    }

    var isEditing: Bool { editDraft != nil }

    var canSaveEdit: Bool {
        !isSaving && (editDraft.map(IncidentEditRules.canSave) ?? false)
    }

    // MARK: - Actions

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard let repository = vault.repository else {
            phase = .failed(String(interface: LocalizedStringResource("incident.error.load")))
            return
        }
        do {
            guard let loadedClient = try await repository.client(id: clientID),
                  let found = try await repository.incidents(for: clientID).first(where: { $0.id == incidentID })
            else {
                phase = .missing
                return
            }
            client = loadedClient
            incident = found
            if let recordID = found.recordID { visit = try await repository.record(id: recordID) }
            phase = .loaded
        } catch {
            phase = .failed(String(interface: LocalizedStringResource("incident.error.load")))
        }
    }

    /// She checked in (off), or wants to keep it in mind again (on). The switch shows the change at once and goes
    /// back if the vault refuses it; the reminder follows only a change the vault kept.
    func setFollowUp(_ isOn: Bool) {
        Task { await setFollowUpAsync(isOn) }
    }

    func setFollowUpAsync(_ isOn: Bool) async {
        guard var current = incident, current.needsFollowUp != isOn, let repository = vault.repository else { return }
        current.needsFollowUp = isOn
        incident = current
        do {
            try await repository.setFollowUp(incidentID: incidentID, needsFollowUp: isOn)
            saveErrorMessage = nil
        } catch {
            current.needsFollowUp = !isOn
            incident = current
            saveErrorMessage = String(interface: LocalizedStringResource("incident.error.save"))
            return
        }
        // The switch shows it in place; VoiceOver hears it was kept (W59).
        toasts?.announce(Self.text(isOn ? .followUpOn : .followUpOff), haptic: true)
        if isOn {
            await remind?(clientID, incidentID)
        } else {
            // The reminder is one per client: it stays while another note of hers still asks for a follow-up.
            let others = (try? await repository.incidents(for: clientID)) ?? []
            if !others.contains(where: { $0.id != incidentID && $0.needsFollowUp }) { await cancelReminder?(clientID) }
        }
    }

    // MARK: - Editing (D70)

    func startEditing() {
        guard let incident, canEdit else { return }
        editDraft = IncidentEditRules.draft(from: incident)
    }

    func cancelEditing() {
        editDraft = nil
    }

    func saveEdit() {
        Task { await saveEditAsync() }
    }

    /// Saves the changed note. After the lock the vault refuses it: the screen says the note is now kept as written.
    func saveEditAsync() async {
        guard canSaveEdit, let incident, let draft = editDraft, let repository = vault.repository,
              let changed = IncidentEditRules.edited(incident, with: draft) else { return }
        guard canEdit else {
            editDraft = nil
            saveErrorMessage = String(interface: LocalizedStringResource("incidentDetail.edit.locked"))
            return
        }
        isSaving = true
        defer { isSaving = false }
        do {
            try await repository.save(changed)
            self.incident = changed
            editDraft = nil
            saveErrorMessage = nil
            // Back to reading: the toast says the change was kept (W60).
            toasts?.show(Self.text(.saved))
        } catch VaultRepositoryError.recordLocked {
            editDraft = nil
            saveErrorMessage = String(interface: LocalizedStringResource("incidentDetail.edit.locked"))
        } catch {
            saveErrorMessage = String(interface: LocalizedStringResource("incident.error.save"))
        }
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Toasts

    enum Message: CaseIterable {
        case saved, followUpOn, followUpOff
    }

    /// The words of its toasts (toasts.md 2.1, W59 and W60). Never what the note says (D76).
    static func text(_ message: Message) -> String {
        switch message {
        case .saved: String(interface: LocalizedStringResource("toast.incident.saved", defaultValue: "Note saved"))
        case .followUpOn:
            String(interface: LocalizedStringResource("toast.incident.followUpOn", defaultValue: "Follow-up on"))
        case .followUpOff:
            String(interface: LocalizedStringResource("toast.incident.followUpOff", defaultValue: "Follow-up off"))
        }
    }
}
