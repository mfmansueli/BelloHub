//
//  ConsentCopy.swift
//  BelloHub
//

import Foundation

/// The copy of a consent signed by link (D188 12.4, D191), in words, ready to show or print as a PDF: the title and
/// version of her text, who signed, when, that "I have read and agree" was ticked, the text code, the words signed, the
/// signature drawing and the selfie. Made on her iPhone from the sealed record; Bello Hub keeps none.
struct ConsentCopy: Equatable, Sendable {
    struct Line: Equatable, Sendable {
        let label: String
        let value: String
    }

    let title: String
    /// "Version 2 · text by Maria Beauty".
    let subtitle: String
    /// "Signed by link".
    let source: String
    /// Name (or guardian), date and time, text code.
    let lines: [Line]
    /// "Ticked “I have read and agree”".
    let agreement: String
    let textHeading: String
    /// The exact words signed; nil when this iPhone does not have that version's words (`missingText` says so).
    let text: String?
    let missingText: String
    let signatureLabel: String
    let signature: Data
    let selfieLabel: String
    let selfie: Data?
    let footer: String
}
