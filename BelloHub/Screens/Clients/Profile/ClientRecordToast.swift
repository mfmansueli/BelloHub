//
//  ClientRecordToast.swift
//  BelloHub
//

import Foundation

/// What the record says after a change about the person. Never her name: a toast can show over another screen.
enum ClientRecordToast: CaseIterable {
    case saved
    case removed
    case remembered
    case forgotten
    case notForgotten
    /// Undo of a removed line that could not be saved.
    case notRestored

    var message: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .saved: LocalizedStringResource("toast.clientRecord.savedInAbout", defaultValue: "Saved in About")
        case .removed: LocalizedStringResource(
            "toast.clientRecord.removedFromAbout", defaultValue: "Removed from About"
        )
        case .remembered: LocalizedStringResource("toast.clientRecord.remembered", defaultValue: "Remembered")
        case .forgotten: LocalizedStringResource("toast.clientRecord.forgotten", defaultValue: "No longer remembered")
        case .notForgotten: LocalizedStringResource(
            "toast.clientRecord.notForgotten", defaultValue: "Couldn't undo. The line is still there."
        )
        case .notRestored: LocalizedStringResource(
            "toast.visit.changeFailed", defaultValue: "Couldn't save that change"
        )
        }
    }
}
