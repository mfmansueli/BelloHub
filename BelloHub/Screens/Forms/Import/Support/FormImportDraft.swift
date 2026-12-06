//
//  FormImportDraft.swift
//  BelloHub
//

/// What reading her form gave: a title when the paper has one, the questions in order, and the lines left out.
struct FormImportDraft: Hashable, Sendable {
    var title: String?
    var questions: [FormImportQuestion]
    var leftOut: [FormImportLeftOut]

    static let empty = FormImportDraft(title: nil, questions: [], leftOut: [])
}
