//
//  TreatmentFlowViewModel+Saved.swift
//  BelloHub
//

import Foundation

/// What was done since the visit was saved, read again each time she comes back to the Saved step from one of its
/// steps (D163, S1). Only what the vault holds; a read that fails leaves what was known, and no step is blocked by it.
extension TreatmentFlowViewModel {
    func refreshSaved() async {
        guard let repository, let record = savedRecord, !record.isDraft else { return }
        if let appointments = try? await repository.appointments(for: clientID) {
            savedProgress.nextAppointment = SavedProgress.nextAppointment(
                in: appointments, besides: visitAppointmentID, now: now()
            )
        }
        if let logs = try? await repository.messageLogs(for: clientID) {
            savedProgress.openedAftercare = SavedProgress.openedAftercare(
                in: logs, since: record.finalizedAt ?? record.createdAt
            )
        }
        if let incidents = try? await repository.incidents(for: clientID) {
            savedProgress.wroteReaction = incidents.contains { $0.recordID == record.id }
        }
    }

    /// The steps of "What now" for this visit.
    func savedSteps(canRemind: Bool) -> [SavedNextSteps.Step] {
        SavedNextSteps.make(
            hasPair: postRequest != nil, hasBooking: visitAppointmentID != nil, withReaction: savedWithReaction,
            canRemind: savedProgress.setReminder || canRemind, asksPhotos: photoForm != nil
        )
    }

    /// The post of this visit's before and after, nil without a pair.
    var postRequest: PhotoPostRequest? {
        PhotoPostRequestRules.request(
            visitPhotos: photos.map(\.photo), procedure: savedRecord?.serviceName ?? serviceName
        )
    }
}
