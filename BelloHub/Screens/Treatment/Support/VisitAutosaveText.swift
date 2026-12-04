//
//  VisitAutosaveText.swift
//  BelloHub
//

import Foundation

/// The words of the pill that shows for a moment after a save of "Register visit" (D172, `VisitSavedPill`): "Draft
/// saved at 11:04", or "Record saved at 11:04" for a record already finalized. The time is on the iPhone's clock, so it
/// matches the status bar.
enum VisitAutosaveText {
    static func saved(at date: Date, isFinalized: Bool, phoneClock: Formatters) -> String {
        let time = BidiIsolate.wrapLeftToRight(phoneClock.time(date))
        let resource = isFinalized
            ? LocalizedStringResource("visitForm.autosave.savedRecord", defaultValue: "Record saved at \(time)")
            : LocalizedStringResource("visitForm.autosave.savedDraft", defaultValue: "Draft saved at \(time)")
        return resource.resolved(in: phoneClock.locale)
    }
}
