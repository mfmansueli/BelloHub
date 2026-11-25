//
//  IncidentDetailViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of a saved incident opened from the record (WORK-03): the note as she wrote it (read only), the
/// visit it belongs to, and its "Follow up with the client" switch, which she turns off once she has checked in. It
/// reads and writes the vault only; nothing leaves the phone.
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

    private let vault: VaultService

    init(clientID: UUID, incidentID: UUID, vault: VaultService) {
        self.clientID = clientID
        self.incidentID = incidentID
        self.vault = vault
    }

    // MARK: - Derived

    var firstName: String { client?.firstName ?? "" }

    /// "Book a check visit": a reaction check for the service of the visit the note is tied to.
    var checkVisitPrefill: NewAppointmentPrefill {
        NewAppointmentPrefill(serviceID: visit?.serviceID, visitType: .reactionCheck)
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
    /// back if the vault refuses it.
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
        }
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }
}
