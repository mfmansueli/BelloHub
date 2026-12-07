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
        /// A header, a footer or a page number every page repeats (C2).
        case pageFurniture
        /// Only for paper or a PDF reader: "Save the file", "Print", an automatic summary (C2).
        case pdfInstruction
        /// Initials or a date beside the signature: the signature records both (C5).
        case coveredBySignature
    }

    let line: Int
    let text: String
    let reason: Reason

    var id: Int { line }
}
