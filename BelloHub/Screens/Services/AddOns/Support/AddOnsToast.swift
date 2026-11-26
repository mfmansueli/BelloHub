//
//  AddOnsToast.swift
//  BelloHub
//

import Foundation

/// The words of the Add-ons toasts (docs/plans/toasts.md S61): the editor closes, or the row leaves the list.
enum AddOnsToast: CaseIterable {
    case saved
    case deleted

    var message: String {
        switch self {
        case .saved: String(interface: LocalizedStringResource("toast.addOns.saved", defaultValue: "Add-on saved"))
        case .deleted:
            String(interface: LocalizedStringResource("toast.addOns.deleted", defaultValue: "Add-on deleted"))
        }
    }
}
