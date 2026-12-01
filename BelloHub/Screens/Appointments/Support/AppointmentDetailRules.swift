//
//  AppointmentDetailRules.swift
//  BelloHub
//

import Foundation

/// Which parts of the appointment screen show (D127): "Before you start" (her note for today, her photo reminder and
/// the checks) only while the visit still holds its time, and only the check lines that say something.
enum AppointmentDetailRules {
    /// The section is about getting ready: once the visit is closed it guides nothing.
    static func showsBeforeYouStart(_ appointment: Appointment) -> Bool {
        appointment.status.holdsTime
    }

    /// The service's own "take before and after photos" reminder (WORK-17), until the visit's record is finalized.
    static func showsPhotoReminder(
        checklist: PreVisitChecklist, appointment: Appointment, record: TreatmentRecord?
    ) -> Bool {
        checklist.remindsPhotos && showsBeforeYouStart(appointment) && (record?.isDraft ?? true)
    }

    /// "{service} does not ask for a patch test" is a fact of her catalog with nothing to do: no line (D125, D127).
    static func showsPatchTestLine(_ status: PatchTestStatus) -> Bool {
        if case .notRequired = status { return false }
        return true
    }
}
