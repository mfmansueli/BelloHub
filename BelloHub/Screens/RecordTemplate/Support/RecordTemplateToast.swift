//
//  RecordTemplateToast.swift
//  BelloHub
//

import Foundation

/// The words of the Record fields toasts (docs/plans/toasts.md S52-S54). The sheets that make these changes close at
/// once, and the list beneath does not show that the quick answers or a field of hers were kept, so the toast says it.
/// A failed switch says the shared `SettingsToastText.saveFailed` (S50).
enum RecordTemplateToast: CaseIterable {
    case answersSaved
    case answersRestored
    case fieldAdded
    case fieldSaved
    case fieldDeleted
    case fieldOff
    case fieldOn

    /// Saving the field sheet: when that moved the field to the other list, the toast says it instead (8I).
    static func saved(wasOn: Bool?, isOn: Bool?) -> Self {
        guard let wasOn, let isOn, wasOn != isOn else { return .fieldSaved }
        return isOn ? .fieldOn : .fieldOff
    }

    var message: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .answersSaved:
            LocalizedStringResource("toast.recordTemplate.answersSaved", defaultValue: "Answers saved")
        case .answersRestored:
            LocalizedStringResource("toast.recordTemplate.answersRestored", defaultValue: "Suggested answers are back")
        case .fieldAdded: LocalizedStringResource("toast.recordField.added", defaultValue: "Field added")
        case .fieldOff: LocalizedStringResource("toast.recordField.off", defaultValue: "Field turned off")
        case .fieldOn: LocalizedStringResource("toast.recordField.on", defaultValue: "Field turned on")
        case .fieldSaved: LocalizedStringResource("toast.recordTemplate.fieldSaved", defaultValue: "Field saved")
        case .fieldDeleted: LocalizedStringResource("toast.recordTemplate.fieldDeleted", defaultValue: "Field deleted")
        }
    }
}
