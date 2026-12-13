//
//  FormUsage.swift
//  BelloHub
//

import Foundation

/// The "Usage" block of a form's detail (F6, A19-detalhe, D219): how many answered (signed, for a consent), how many
/// links still wait for the client and how many expired. A form counts its answers (they can come from more than a
/// link); a consent and the health form count their answered links. Turned-off links count nowhere.
struct FormUsage: Equatable {
    /// Answered, or signed for a consent.
    let done: Int
    let waiting: Int
    let expired: Int
    /// The health form only (#32, D309): clients whose last form is due for an update; nil leaves the row out.
    var toUpdate: Int?

    /// `answers` is nil when the answers were not read: the links' count is used instead, never a guess of zero.
    static func make(kind: CustomFormKind?, answers: Int?, linkStates: [FormLinkState]) -> FormUsage {
        let answeredLinks = linkStates.count(where: { $0 == .answered })
        let done = kind == .questions ? (answers ?? answeredLinks) : answeredLinks
        return FormUsage(
            done: done, waiting: linkStates.count(where: \.isOpen), expired: linkStates.count(where: { $0 == .expired })
        )
    }
}
