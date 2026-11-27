//
//  CredentialsToast.swift
//  BelloHub
//

import Foundation

/// The words of the credentials toasts (docs/plans/toasts.md S27-S30). The editor sheet closes on a save and the row
/// leaves on a delete, so the list beneath does not say either happened; the toast does.
enum CredentialsToast: CaseIterable {
    case saved
    /// The editor sheet stays open with what she typed.
    case notSaved
    case deleted

    var message: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .saved: LocalizedStringResource("toast.credentials.saved", defaultValue: "Credential saved")
        case .notSaved:
            LocalizedStringResource("toast.credentials.notSaved", defaultValue: "Couldn't save the credential")
        case .deleted: LocalizedStringResource("toast.credentials.deleted", defaultValue: "Credential deleted")
        }
    }
}
