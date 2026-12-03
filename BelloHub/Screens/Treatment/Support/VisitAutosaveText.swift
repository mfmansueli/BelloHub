//
//  VisitAutosaveText.swift
//  BelloHub
//

import Foundation

/// The subtitle of "Register visit" (10B, 10N, 10O, 10P), as the form builder does it: where the draft stands. Before
/// anything is written it says the form saves by itself; a draft opened again says "Draft saved" without a time, since
/// the vault keeps no time of the last edit, until the next save gives one. A record already finalized says so.
enum VisitAutosaveText {
    /// `phoneClock`: the time must match the status bar.
    static func subtitle(
        _ state: AutosaveState, isFinalized: Bool, hasStoredDraft: Bool, phoneClock: Formatters
    ) -> String {
        resource(state, isFinalized: isFinalized, hasStoredDraft: hasStoredDraft, phoneClock: phoneClock)
            .resolved(in: phoneClock.locale)
    }

    private static func resource(
        _ state: AutosaveState, isFinalized: Bool, hasStoredDraft: Bool, phoneClock: Formatters
    ) -> LocalizedStringResource {
        switch state {
        case .idle:
            return hasStoredDraft ? "visitForm.autosave.savedDraftEarlier" : "visitForm.autosave.byItself"
        case .saving:
            return "visitForm.autosave.saving"
        case .saved(let date):
            let time = BidiIsolate.wrapLeftToRight(phoneClock.time(date))
            return isFinalized
                ? LocalizedStringResource("visitForm.autosave.savedRecord", defaultValue: "Record saved at \(time)")
                : LocalizedStringResource("visitForm.autosave.savedDraft", defaultValue: "Draft saved at \(time)")
        case .failed:
            return "visitForm.autosave.notSaved"
        }
    }
}
