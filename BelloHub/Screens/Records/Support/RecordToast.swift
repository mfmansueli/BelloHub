//
//  RecordToast.swift
//  BelloHub
//

import Foundation

/// The words of the toasts the record screens raise (docs/plans/toasts.md section 2.1, rows W44 and W51 to W63): one
/// owner per message. Privacy (D76): a photo is only "a photo", a correction only "a correction"; nothing from the
/// record is ever in a toast.
enum RecordToast {
    /// W44, W55, W57: who can see the photo changed.
    static var photoUpdated: String {
        String(interface: LocalizedStringResource("toast.photo.updated", defaultValue: "Photo updated"))
    }

    /// W55: the photo could not be changed (the vault is closed or the photo went).
    static var photoChangeFailed: String {
        String(interface: LocalizedStringResource(
            "toast.photo.changeFailed", defaultValue: "Couldn't update the photo"
        ))
    }

    /// W56: the photo could not be read to share it.
    static var photoUnreadable: String {
        String(interface: LocalizedStringResource("toast.photo.unreadable", defaultValue: "Couldn't open this photo"))
    }

    /// W51: the sheet closed.
    static var dayChanged: String {
        String(interface: LocalizedStringResource("toast.visitDetail.dayChanged", defaultValue: "Visit day changed"))
    }

    /// W51: drawn in the sheet, which stays open.
    static var dayFailed: String {
        String(interface: LocalizedStringResource(
            "toast.visitDetail.dayFailed", defaultValue: "Couldn't change the day"
        ))
    }

    /// W52: the menu item that did it goes away.
    static var linked: String {
        String(interface: LocalizedStringResource(
            "toast.visitDetail.linked", defaultValue: "Linked to the appointment"
        ))
    }

    /// W53: the sheet closed; the log is append-only, so no Undo.
    static var correctionAdded: String {
        String(interface: LocalizedStringResource("toast.record.correctionAdded", defaultValue: "Correction added"))
    }

    /// W53: nothing was written.
    static var correctionFailed: String {
        String(interface: LocalizedStringResource(
            "toast.record.correctionFailed", defaultValue: "Couldn't add the correction"
        ))
    }

    /// W63: the row leaves the list.
    static var photoMoved: String {
        String(interface: LocalizedStringResource(
            "toast.organize.photoMoved", defaultValue: "Photo moved to the visit"
        ))
    }

    /// W63: nothing moved.
    static var photoMoveFailed: String {
        String(interface: LocalizedStringResource(
            "toast.organize.photoMoveFailed", defaultValue: "Couldn't move the photo"
        ))
    }
}
