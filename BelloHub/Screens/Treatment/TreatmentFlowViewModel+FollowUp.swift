//
//  TreatmentFlowViewModel+FollowUp.swift
//  BelloHub
//

import Foundation

/// What the Saved step offers after the visit (RECORDS-TREATMENT-03 and -14): the aftercare message with the check-in
/// link, and when she noted a reaction, the reaction note, a check visit and a reminder to check in.
extension TreatmentFlowViewModel {
    /// The visit of this record, when it belongs to one: the aftercare message is about it.
    var visitAppointmentID: UUID? {
        savedRecord?.appointmentID ?? request.appointmentID ?? appointment?.id
    }

    /// She marked the result as a reaction or described one. Bello Hub only repeats what she wrote.
    var savedWithReaction: Bool {
        guard let savedRecord else { return false }
        return savedRecord.result == .reaction
            || !(savedRecord.reaction?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }

    /// "Book a check visit": the same service, as a reaction check, with no time chosen yet.
    var reactionCheckPrefill: NewAppointmentPrefill {
        NewAppointmentPrefill(serviceID: returnVisitPrefill.serviceID, visitType: .reactionCheck)
    }

    /// "Log a reaction": the reaction note, tied to this visit.
    var reactionSheet: RecordSheet {
        .incident(clientID: clientID, appointmentID: visitAppointmentID, recordID: savedRecord?.id)
    }
}
