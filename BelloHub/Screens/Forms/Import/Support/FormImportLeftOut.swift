//
//  FormImportLeftOut.swift
//  BelloHub
//

/// A line of her form that does not become a question, and why: the review lists them under "Left out".
struct FormImportLeftOut: Identifiable, Hashable, Sendable {
    enum Reason: String, Hashable, Sendable {
        /// Name, date, signature, phone, e-mail, address: the app already asks or records them.
        case personalDetails
        /// A heading, an instruction or a paragraph (a declaration, a note): text, not a question.
        case notAQuestion
    }

    let line: Int
    let text: String
    let reason: Reason

    var id: Int { line }
}
