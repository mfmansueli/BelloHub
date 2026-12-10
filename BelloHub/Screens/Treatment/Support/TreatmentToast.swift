//
//  TreatmentToast.swift
//  BelloHub
//

import Foundation

/// The words of the toasts the visit form raises (docs/plans/toasts.md section 2.1, rows W38 to W49): one owner per
/// message, so the flow and its tests read the same text. Privacy (D76): never a client, a service or anything from the
/// record; a photo is only "a photo".
enum TreatmentToast {
    /// W38: the flow closed and the draft waits for her.
    static var draftKept: String {
        String(interface: LocalizedStringResource("toast.visitForm.draftKept", defaultValue: "Draft kept"))
    }

    /// W39: confirmed in the dialog; its photos went too, so no Undo.
    static var draftDeleted: String {
        String(interface: LocalizedStringResource("toast.visitForm.draftDeleted", defaultValue: "Draft deleted"))
    }

    /// W41: the camera closed and the tile appeared; VoiceOver hears it.
    static var photoSaved: String {
        String(interface: LocalizedStringResource("toast.visitForm.photoSaved", defaultValue: "Photo saved"))
    }

    /// W42: a photo from the library is on the form; VoiceOver hears it.
    static var photoAdded: String {
        String(interface: LocalizedStringResource("toast.visitForm.photoAdded", defaultValue: "Photo added"))
    }

    /// W45: the tile went at once, with Undo.
    static var photoDeleted: String {
        String(interface: LocalizedStringResource("toast.visitForm.photoDeleted", defaultValue: "Photo deleted"))
    }

    /// W45: Undo put the photo back on the form.
    static var photoBack: String {
        String(interface: LocalizedStringResource("toast.visitForm.photoBack", defaultValue: "Photo restored"))
    }

    /// W45: the photo could not be put back or removed.
    static var photoChangeFailed: String {
        String(interface: LocalizedStringResource(
            "toast.visitForm.photoFailed", defaultValue: "Couldn't restore the photo"
        ))
    }

    /// P8 (F14): the follow-up photos wait in "To send" for their day; the row says the day, VoiceOver hears it.
    static var photosPlanned: String {
        String(interface: LocalizedStringResource(
            "toast.visitForm.photosPlanned", defaultValue: "Follow-up photos planned"
        ))
    }

    /// W46: an answer, a product or a choice kept for her next visits.
    static var savedForNextTime: String {
        String(interface: LocalizedStringResource("toast.visitForm.reuseSaved", defaultValue: "Saved for next time"))
    }

    /// Owner 2026-11-28: one of her answers or choices left her template from the visit form's list; the row goes in
    /// view, so VoiceOver hears it.
    static var optionDeleted: String {
        String(interface: LocalizedStringResource("toast.visitForm.optionDeleted", defaultValue: "Option deleted"))
    }

    /// Owner 2026-11-28: a choice of her own field cannot go, because a choice field keeps at least two options.
    static var optionKeepsTwo: String {
        String(interface: LocalizedStringResource(
            "toast.visitForm.optionKeepsTwo", defaultValue: "A field with options needs at least two"
        ))
    }

    /// W46: her saved options could not be reached.
    static var reuseFailed: String {
        String(interface: LocalizedStringResource(
            "toast.visitForm.reuseFailed", defaultValue: "Couldn't save it for next time"
        ))
    }

    /// "5 fields repeated", with Undo (D163, R7).
    static func repeated(_ count: Int) -> String {
        String(interface: LocalizedStringResource(
            "toast.visitForm.repeated", defaultValue: "\(count) fields repeated"
        ))
    }

    /// The visit is saved, but its reaction could not be written as a note of its own.
    static var reactionFailed: String {
        String(interface: LocalizedStringResource(
            "toast.visitForm.reactionFailed",
            defaultValue: "Visit saved, but not the reaction. Log it from the visit."
        ))
    }

    /// W47: the record is saved, but its booking does not count for the plan yet; Try again.
    static var planLinkFailed: String {
        String(interface: LocalizedStringResource(
            "toast.visitForm.planLinkFailed", defaultValue: "Saved · couldn't add it to the plan"
        ))
    }

    /// W49: the label flips in place; VoiceOver hears it.
    static var reminderTomorrow: String {
        String(interface: LocalizedStringResource(
            "toast.visitForm.reminderTomorrow", defaultValue: "Reminder set for tomorrow"
        ))
    }
}
