//
//  ServicesToast.swift
//  BelloHub
//

import Foundation

/// The words of the Services toasts (docs/plans/toasts.md S58, S59). The editor closes, or the row leaves the list,
/// so nothing on screen says the change was kept.
enum ServicesToast: CaseIterable {
    case saved
    case deleted
    /// Deleted, and the visits still to come that used it stay booked with its name.
    case deletedVisitsStay
    /// A category deleted (PICK-2): its row leaves the Categories list; its services stay, with no category.
    case categoryDeleted
    /// "Same service twice" merged (D211): the copies leave the list.
    case merged

    var message: String {
        switch self {
        case .saved:
            String(interface: LocalizedStringResource("toast.services.saved", defaultValue: "Service saved"))
        case .deleted:
            String(interface: LocalizedStringResource("toast.services.deleted", defaultValue: "Service deleted"))
        case .deletedVisitsStay:
            String(interface: LocalizedStringResource(
                "toast.services.deletedVisitsStay", defaultValue: "Service deleted · booked visits stay"
            ))
        case .categoryDeleted:
            String(interface: LocalizedStringResource(
                "toast.services.categoryDeleted", defaultValue: "Category deleted"
            ))
        case .merged:
            String(interface: LocalizedStringResource("toast.services.merged", defaultValue: "Copies merged"))
        }
    }
}
