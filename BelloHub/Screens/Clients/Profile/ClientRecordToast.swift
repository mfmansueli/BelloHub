//
//  ClientRecordToast.swift
//  BelloHub
//

import Foundation

/// What the record says after a change about the person. Never her name: a toast can show over another screen.
enum ClientRecordToast: CaseIterable {
    case saved
    case removed

    var message: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .saved: LocalizedStringResource("toast.clientRecord.savedInAbout", defaultValue: "Saved in About")
        case .removed: LocalizedStringResource(
            "toast.clientRecord.removedFromAbout", defaultValue: "Removed from About"
        )
        }
    }
}
