//
//  FormImportDraft.swift
//  BelloHub
//

/// What reading her form gave: a title when the paper has one, its words to the client (the form's description), the
/// questions in order, with its sections, photo requests and signature, and the lines left out.
struct FormImportDraft: Hashable, Sendable {
    var title: String?
    var questions: [FormImportQuestion]
    var leftOut: [FormImportLeftOut]
    /// What the document says to the client before the questions ("Please answer every question"), word for word.
    var details: String = ""

    static let empty = FormImportDraft(title: nil, questions: [], leftOut: [])

    /// The document's own questions: not headings and not what the import added.
    var documentQuestions: [FormImportQuestion] {
        questions.filter { !$0.isAddition && $0.question.kind.isQuestion }
    }
}
