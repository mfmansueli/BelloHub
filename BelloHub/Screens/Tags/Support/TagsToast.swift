//
//  TagsToast.swift
//  BelloHub
//

import Foundation

/// The words of the Tags toasts (docs/plans/toasts.md S63). The tag sheet closes on save and the row of a deleted tag
/// simply goes, so nothing on the list says the change was kept; the toast says it.
enum TagsToast: CaseIterable {
    case saved
    case deleted
    /// "Same tag twice" merged (D211).
    case merged

    var message: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .saved: LocalizedStringResource("toast.tags.saved", defaultValue: "Tag saved")
        case .deleted: LocalizedStringResource("toast.tags.deleted", defaultValue: "Tag deleted")
        case .merged: LocalizedStringResource("toast.tags.merged", defaultValue: "Copies merged")
        }
    }
}
