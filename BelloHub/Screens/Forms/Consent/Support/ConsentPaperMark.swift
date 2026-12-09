//
//  ConsentPaperMark.swift
//  BelloHub
//

/// A line of her paper consent that asks for something the signing records itself (F5c, D226): a signature, initials, a
/// date, the client's name or another personal detail. It is not copied into the text; the editor lists it with what
/// takes its place.
struct ConsentPaperMark: Identifiable, Hashable, Sendable {
    enum Kind: String, Hashable, Sendable {
        /// The client's full name: always asked when she signs.
        case name
        /// The signature: always asked.
        case signature
        /// Initials (`rubrica`): the signature covers them until consents ask for initials on each page (P3).
        case initials
        /// The date or the place and date: the signature records when.
        case date
        /// Birth date, phone, e-mail, address: already in her record.
        case personal
    }

    let kind: Kind
    /// The line as printed ("Client signature: ________").
    let source: String
    /// 1-based, in reading order.
    let line: Int

    var id: String { "\(line).\(kind.rawValue)" }
}
