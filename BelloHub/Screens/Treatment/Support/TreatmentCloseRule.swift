//
//  TreatmentCloseRule.swift
//  BelloHub
//

import Foundation

/// What closing the visit form does once the last save has run (WORK-10). A change that could not be saved (the vault
/// refused it, or a finalized record has a needed field cleared) is never dropped in silence: she is asked first. A
/// draft that is safely stored asks to keep or delete it; anything else closes at once.
enum TreatmentCloseRule {
    enum Decision: Equatable, Sendable {
        case close
        case askAboutDraft
        case askAboutUnsavedChange
    }

    /// `isDraft` is nil when nothing was ever stored (an empty form); `autosave` is the state after the last save.
    static func decide(isDraft: Bool?, autosave: AutosaveState) -> Decision {
        if autosave == .failed { return .askAboutUnsavedChange }
        return isDraft == true ? .askAboutDraft : .close
    }
}
