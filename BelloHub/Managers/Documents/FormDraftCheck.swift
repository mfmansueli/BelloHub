//
//  FormDraftCheck.swift
//  BelloHub
//

/// One thing the deterministic import could not decide, put to the model (form import fidelity, C8): whether a set of
/// answers allows one or several, or what a line is. Only the document's words go in; the model only picks a verdict,
/// so it can never change or add a word.
struct FormDraftCheck: Hashable, Sendable {
    enum Question: String, Hashable, Sendable {
        /// One answer, or several?
        case oneOrSeveral
        /// A question, a heading or an instruction?
        case whatIsIt
    }

    /// The item's place in the draft.
    let index: Int
    let question: Question
    let text: String
    let options: [String]

    /// What it costs in the model's small context, in characters.
    var size: Int { text.count + options.reduce(0) { $0 + $1.count + 3 } + 24 }
}
