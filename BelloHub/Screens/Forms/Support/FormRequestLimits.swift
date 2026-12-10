//
//  FormRequestLimits.swift
//  BelloHub
//

import Foundation

/// What the builder lets her ask for in photo and file requests (D188, C1, C2), with no IO: the counts the stepper of
/// one request offers once the rest of the form is counted, whether one more request still fits, how a new one starts,
/// and what a suggestion of her profession fills in. The numbers themselves are `FormRequestRules`' (shared with the
/// server and the page); this only turns them into what the builder's tiles and steppers allow, so the builder never
/// makes a form the server would refuse.
enum FormRequestLimits {
    /// The counts one request may ask for: its kind's range (1 to 4 photos, 1 to 3 files), capped by what the other
    /// questions leave of the form's 10 items. Nil for a kind that is not a request, or when nothing is left.
    static func counts(
        for kind: FormQuestionKind, in questions: [CustomFormQuestion], editing id: UUID? = nil
    ) -> ClosedRange<Int>? {
        let range: ClosedRange<Int>
        switch kind {
        case .photoRequest: range = FormRequestRules.photoCounts
        case .fileRequest: range = FormRequestRules.fileCounts
        case .text, .number, .singleChoice, .multipleChoice, .yesNo, .section, .signature: return nil
        }
        let elsewhere = FormRequestRules.itemCount(of: questions.filter { $0.id != id })
        let left = FormRequestRules.maxItemsPerForm - elsewhere
        guard left >= range.lowerBound else { return nil }
        return range.lowerBound...min(range.upperBound, left)
    }

    /// Whether the builder still offers a new request of this kind: the form has room for one more question and for
    /// at least one more photo or file.
    static func canAdd(_ kind: FormQuestionKind, to questions: [CustomFormQuestion]) -> Bool {
        questions.count < CustomFormRules.maxQuestions && counts(for: kind, in: questions) != nil
    }

    /// A new request as its editor opens: one photo for Before with tips, required, since the photos are what the
    /// visit needs; one file, optional, since an exam is often something the client does not have. Nil when it does
    /// not fit.
    static func newRequest(_ kind: FormQuestionKind, in questions: [CustomFormQuestion]) -> CustomFormQuestion? {
        guard kind.isRequest, canAdd(kind, to: questions) else { return nil }
        return FormRequestRules.normalized(CustomFormQuestion(text: "", kind: kind, isRequired: kind == .photoRequest))
    }

    /// A "what to photograph" suggestion tapped: its words become what is asked, its details how to take them (D199),
    /// and its count the number of photos, kept within what the form still allows.
    static func applying(
        _ preset: ProfessionPhotoPreset, to question: CustomFormQuestion, in questions: [CustomFormQuestion]
    ) -> CustomFormQuestion {
        var updated = FormRequestRules.normalized(question)
        updated.text = preset.title
        updated.photo?.details = FormRequestRules.cleanedDetails(preset.details)
        if let counts = counts(for: .photoRequest, in: questions, editing: question.id) {
            updated.photo?.count = FormRequestRules.clamped(preset.count, to: counts)
        }
        return updated
    }

    /// A file suggestion tapped: its words become what is asked.
    static func applying(
        _ suggestion: ProfessionFileSuggestion, to question: CustomFormQuestion
    ) -> CustomFormQuestion {
        var updated = question
        updated.text = suggestion.title
        return updated
    }

    /// The suggestions of all her professions, each once, in the catalog's order.
    static func merged<Item: Identifiable>(_ lists: [[Item]]) -> [Item] where Item.ID == String {
        var seen: Set<String> = []
        return lists.flatMap(\.self).filter { seen.insert($0.id).inserted }
    }
}
