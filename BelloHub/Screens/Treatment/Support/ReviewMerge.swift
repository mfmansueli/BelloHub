//
//  ReviewMerge.swift
//  BelloHub
//

import Foundation

/// The rules of the review step (docs/12-AI-AND-VOICE.md section 4, CV-DT6/DT7, D303): what the technology proposed
/// becomes one row per field with a check (checked = use), and only "Add to visit" puts anything into the form's draft
/// (D129d). A row starts checked: she reads the whole review before it goes anywhere, and the form is still a draft she
/// reads and finalizes herself. A field that already held something shows before → now, never overwritten silently. A
/// word her list does not have is kept for this visit only (MR-C16), never thrown away. A pending row (still possible
/// in the model) writes nothing, and `aiAssisted` is set only from a finished review.
enum ReviewMerge {
    /// The rows, plus how many proposed values were turned away because they cannot be an answer at all (a number
    /// that is not one, a yes/no that is neither).
    struct Proposals: Equatable, Sendable {
        var items: [ReviewProposal]
        var rejectedCount: Int
    }

    /// One row per field the draft filled, in the form's order. A key that is not a field of her form and a blank
    /// value make no row; a value that cannot be that field's answer (a number that is not one) is counted so the
    /// screen can say it left something out. `current` is the visit as it is now (the row shows what it replaces);
    /// `products` are the product names she already has, so a product she never listed reads as new.
    static func proposals(
        from draft: StructuredRecordDraft, fields: [TreatmentFormField], current: TreatmentDraft = TreatmentDraft(),
        products: [String] = [], locale: Locale
    ) -> Proposals {
        var items: [ReviewProposal] = []
        var rejected = 0
        for field in fields {
            guard let raw = draft.values[field.key]?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !raw.isEmpty else { continue }
            guard let answer = valid(raw, for: field, products: products, locale: locale) else {
                rejected += 1
                continue
            }
            let before = current.value(for: field.key).trimmingCharacters(in: .whitespacesAndNewlines)
            items.append(ReviewProposal(
                field: field, proposed: answer.value,
                previous: before.isEmpty || before == answer.value ? nil : before,
                newWords: answer.newWords, decision: .accepted
            ))
        }
        return Proposals(items: items, rejectedCount: rejected)
    }

    /// Nothing is checked: "Add to visit" goes back to the visit with nothing written (CV-DT7).
    static func nothingUsed(_ items: [ReviewProposal]) -> Bool {
        !items.contains { $0.finalValue != nil }
    }

    /// The fields the technology left empty: the review says they stay empty instead of guessed.
    static func notMentioned(_ items: [ReviewProposal], fields: [TreatmentFormField]) -> [TreatmentFormField] {
        let proposed = Set(items.map(\.field.key))
        return fields.filter { !proposed.contains($0.key) }
    }

    /// Every card has an answer from her.
    static func isComplete(_ items: [ReviewProposal]) -> Bool {
        !items.contains(where: \.isPending)
    }

    /// The draft with what she accepted or edited written in. Dropped and pending cards write nothing.
    static func apply(_ items: [ReviewProposal], to draft: TreatmentDraft) -> TreatmentDraft {
        var merged = draft
        for item in items {
            guard let value = item.finalValue else { continue }
            merged.set(value, for: item.field.key)
        }
        return merged
    }

    /// "How did it go?" after the review: a reaction she kept marks the visit as one when she chose no result yet
    /// (the prototype's dictation fills both); a result she already chose is never changed.
    static func result(after items: [ReviewProposal], current: RecordResult?) -> RecordResult? {
        guard current == nil else { return current }
        let keptReaction = items.contains { $0.field.role == .reaction && $0.finalValue != nil }
        return keptReaction ? .reaction : nil
    }

    /// True only after a finished review in which at least one value that came from the proposal was kept. A review
    /// where she dropped everything saves a record the technology did not write.
    static func isAIAssisted(_ items: [ReviewProposal]) -> Bool {
        isComplete(items) && items.contains { $0.finalValue != nil }
    }

    // MARK: - Private

    private struct Answer {
        let value: String
        var newWords: [String] = []
    }

    /// The proposed text as an answer for the field, or nil when it cannot be one. A choice is written the way her
    /// list writes it; a word the list does not have stays as heard, marked new.
    private static func valid(
        _ text: String, for field: TreatmentFormField, products: [String], locale: Locale
    ) -> Answer? {
        switch field.input {
        case .text:
            return Answer(value: text)
        case .products:
            return Answer(value: text, newWords: unknown(TreatmentAnswerFormat.items(text), among: products))
        case .number:
            if case .value = PriceInput(text, locale: locale) { return Answer(value: text) }
            return nil
        case .choice(let options):
            if let known = OptionNameRules.match(text, in: options) { return Answer(value: known) }
            return Answer(value: text, newWords: [text])
        case .multiChoice(let options):
            let parts = TreatmentAnswerFormat.items(text)
            guard !parts.isEmpty else { return nil }
            return Answer(
                value: TreatmentAnswerFormat.join(parts.map { OptionNameRules.match($0, in: options) ?? $0 }),
                newWords: unknown(parts, among: options)
            )
        case .yesNo:
            let answer = [RecordFieldEntry.yes, RecordFieldEntry.no].first { $0 == text.lowercased() }
            return answer.map { Answer(value: $0) }
        }
    }

    private static func unknown(_ words: [String], among known: [String]) -> [String] {
        words.filter { OptionNameRules.match($0, in: known) == nil }
    }
}
