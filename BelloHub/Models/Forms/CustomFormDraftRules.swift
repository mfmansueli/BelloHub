//
//  CustomFormDraftRules.swift
//  BelloHub
//

import Foundation

/// When a draft is worth keeping and where she stopped in it. No IO.
enum CustomFormDraftRules {
    /// Something she would miss: a word, a question, points, or a change to the saved form. An untouched blank form or
    /// an untouched copy of the saved one is not a draft.
    static func isWorthKeeping(_ draft: CustomFormDraft, comparedTo initial: CustomForm) -> Bool {
        if draft.openQuestion != nil || draft.openIndicator != nil { return true }
        return CustomFormRules.differs(draft.form, from: initial)
    }

    /// The question she stopped at, 1-based: the one open in its editor, else the first one still missing something,
    /// else the last. Nil with no question.
    static func stoppedAt(_ draft: CustomFormDraft) -> Int? {
        if let open = draft.openQuestion { return open.number ?? draft.form.questions.count + 1 }
        let unfinished = draft.form.questions.firstIndex { CustomFormRules.issue(of: $0) != nil }
        if let unfinished { return unfinished + 1 }
        return draft.form.questions.isEmpty ? nil : draft.form.questions.count
    }

    /// The drafts of forms never saved, the latest first; a saved form's draft shows on that form instead.
    static func newForms(_ drafts: [CustomFormDraft], saved: [CustomForm]) -> [CustomFormDraft] {
        let savedIDs = Set(saved.map(\.formID))
        return drafts.filter { !savedIDs.contains($0.id) }
            .sorted { ($0.updatedAt, $0.id.uuidString) > ($1.updatedAt, $1.id.uuidString) }
    }
}
