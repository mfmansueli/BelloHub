//
//  FormImportReview.swift
//  BelloHub
//

/// Why the import asks her to look at a question (form import fidelity, C7): it kept the question, as the document has
/// it, but could not be sure of one thing. Never a reason to drop it.
enum FormImportReview: String, Hashable, Sendable, CaseIterable {
    /// The document does not say whether one answer or several are allowed: several are, until she says otherwise.
    case choiceKind
    /// A line for a name, a date, a phone or an e-mail: the app may already know it.
    case alreadyKnown
    /// "Mark on the drawing": the link has no drawing, so the question asks in words and offers a photo.
    case diagram
    /// Longer than a question (or more answers than a question) may have: she shortens it before sending.
    case tooLong
    /// Words the import could not place as a question, a heading or an answer.
    case unclear
}
