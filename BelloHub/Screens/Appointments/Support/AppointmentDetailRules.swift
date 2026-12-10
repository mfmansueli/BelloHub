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

    /// D177: "No photo yet · Take photo" while the client has no photo, on a visit that holds its time or took place
    /// (she is there, or was); never on one cancelled or missed.
    static func showsPhotoLine(clientHasPhoto: Bool, appointment: Appointment) -> Bool {
        !clientHasPhoto && (appointment.status.holdsTime || appointment.status == .completed)
    }

    /// "Consent · Signed" says a consent of hers is signed; while the one her service suggests still waits for a
    /// signature (P8, F13) that line would read as if it were, so the card's row for it speaks alone.
    static func showsSignedConsent(_ checklist: PreVisitChecklist) -> Bool {
        !checklist.care.actionable.contains(where: \.isSuggested)
    }

    /// "{service} does not ask for a patch test" is a fact of her catalog with nothing to do: no line (D125, D127).
    static func showsPatchTestLine(_ status: PatchTestStatus) -> Bool {
        if case .notRequired = status { return false }
        return true
    }
}
