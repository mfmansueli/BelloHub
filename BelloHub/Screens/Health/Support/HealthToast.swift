//
//  HealthToast.swift
//  BelloHub
//

import Foundation

/// The toasts of Health and consents and Client forms (docs/plans/toasts.md 2.4, C35 to C41): the sheets close on
/// save or delete, so the toast says what was kept on the folder beneath. Never what the paper says or whose it is
/// (D76: nothing from a record reaches a toast).
enum HealthToast: CaseIterable {
    /// A consent, health form or patch test was saved.
    case saved
    /// A consent or health form was deleted (no Undo: she confirmed).
    case deleted
    /// The photo or file she picked never reached the sheet (the picker or the importer failed).
    case fileFailed
    /// Client forms: the questions were saved (said to VoiceOver; the button shows it in place).
    case questionsSaved

    var kind: ToastKind {
        self == .fileFailed ? .problem : .done
    }

    var text: String {
        switch self {
        case .saved: String(interface: LocalizedStringResource("toast.health.saved", defaultValue: "Saved"))
        case .deleted: String(interface: LocalizedStringResource("toast.health.deleted", defaultValue: "Deleted"))
        case .fileFailed:
            String(interface: LocalizedStringResource(
                "toast.health.fileFailed", defaultValue: "Couldn't add this file"
            ))
        case .questionsSaved:
            String(interface: LocalizedStringResource(
                "toast.health.questionsSaved", defaultValue: "Questions saved"
            ))
        }
    }
}
