//
//  TreatmentFlowViewModel+Review.swift
//  BelloHub
//

import Foundation

/// The review step (5.4, CV-DT6–DT9): she checks or unchecks every proposed field, and only "Add to visit" puts
/// anything into the form. The gate itself is `ReviewMerge`; this file keeps the rows' state and hands the used answers
/// to the draft.
extension TreatmentFlowViewModel {
    /// The fields the technology left empty, which the review says stay empty.
    var notMentioned: [TreatmentFormField] {
        ReviewMerge.notMentioned(proposals, fields: reviewFields)
    }

    /// Check or uncheck a row; she can switch as often as she likes before "Add to visit".
    func setUse(_ key: String, _ uses: Bool) {
        guard let index = proposals.firstIndex(where: { $0.field.key == key }) else { return }
        proposals[index].decision = uses ? .accepted : .dropped
    }

    /// Never dimmed (CV-R2): with nothing checked it still goes back to the visit (CV-DT7).
    var canSaveReview: Bool { !isSaving }

    /// Nothing is checked: the line under the rows says what the button does then (CV-DT7).
    var nothingChecked: Bool { ReviewMerge.nothingUsed(proposals) }

    /// Puts the used answers into the visit form and goes back to it; the draft saves them. `aiAssisted` is set here
    /// and only here, from a finished review. Nothing is finalized: she reads the form and finalizes it herself
    /// (D129d). With nothing checked she goes back to the visit as it was (D303): her words are not written as a note
    /// behind her back; the notes row is one of the rows she could have kept.
    func saveReview() async {
        guard canSaveReview, ReviewMerge.isComplete(proposals) else { return }
        let kept = proposals.filter { $0.finalValue != nil }
        defer {
            proposals = []
            returnToForm()
        }
        guard !kept.isEmpty else { return }
        var merged = ReviewMerge.apply(proposals, to: draft)
        merged.result = ReviewMerge.result(after: proposals, current: merged.result)
        showsValidation = true
        draft = merged
        aiAssisted = aiAssisted || ReviewMerge.isAIAssisted(proposals)
        extras.dictatedKeys.formUnion(kept.map(\.field.key))
        keepNewWords(of: kept)
        draftChanged()
        await autosaveNow()
    }

    func saveReviewTapped() { Task { await saveReview() } }

    // MARK: - Private

    /// A word her list does not have is used on this visit only, like "+ New option" (D297): it leads the field's
    /// list, and the newest one is offered for her suggestions.
    private func keepNewWords(of kept: [ReviewProposal]) {
        for item in kept {
            let key = item.field.key
            for word in item.newWords where OptionNameRules.match(word, in: newWords.words[key] ?? []) == nil {
                newWords.words[key, default: []].append(word)
            }
        }
        if let last = kept.last(where: { !$0.newWords.isEmpty }), let word = last.newWords.last {
            newWords.offer = VisitNewWords.Offer(fieldKey: last.field.key, word: word)
        }
    }
}
