//
//  FormImportKindRules.swift
//  BelloHub
//

/// What the paper looks like, so the review opens on it (forms plan decision 7, F3c-tipo, D225), with no IO and no
/// model: the same answer on every iPhone, with or without Apple Intelligence, and she changes it with the Tipo picker.
/// A consent is mostly text to read and at most one thing to answer; a health form is one whose questions are mostly
/// ones the health form already asks; anything else is a form of her questions.
enum FormImportKindRules {
    /// Words of running text (paragraphs, declarations) that make a page with at most one question a consent.
    static let consentText = 280
    /// The health form needs at least this many of its questions on the paper.
    static let healthMatches = 3
    /// ... and they must be at least this share of the paper's questions.
    static let healthShare = 0.4

    static func suggested(draft: FormImportDraft, health: FormHealthImport?, allowsConsent: Bool) -> FormImportKind {
        let asked = askedCount(draft)
        if allowsConsent, asked <= 1, textLength(draft) >= consentText { return .consent }
        if let health, health.matches.count >= healthMatches,
           Double(health.matches.count) >= Double(asked) * healthShare {
            return .health
        }
        return .questions
    }

    /// The paper's own questions the client answers: not headings, signatures or what the import added.
    static func askedCount(_ draft: FormImportDraft) -> Int {
        draft.documentQuestions.filter { $0.question.kind != .signature }.count
    }

    /// The characters of running text: the words to the client and the paragraphs that are not questions.
    static func textLength(_ draft: FormImportDraft) -> Int {
        let paragraphs = draft.leftOut.filter { $0.reason == .notAQuestion }.map(\.text.count).reduce(0, +)
        let signed = draft.questions.filter { $0.question.kind == .signature }.map(\.question.text.count)
            .reduce(0, +)
        return draft.details.count + paragraphs + signed
    }
}
