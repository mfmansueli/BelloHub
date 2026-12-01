//
//  ClientFormAnswerLine.swift
//  BelloHub
//

import Foundation

/// An answer to one of her own forms as the record's History and Documents list it (D128). FORMS-C fills these from
/// the answers it keeps (title, version, her rule's result once reviewed); the record only shows them and opens the
/// review through `ClientNewsItem.Target.formAnswer`.
struct ClientFormAnswerLine: Identifiable, Hashable, Sendable {
    let id: UUID
    let formTitle: String
    let version: Int
    /// When the client sent it.
    let at: Date
    /// What her rule says, once she reviewed it; never shown to the client.
    var result: String?
    var isReviewed: Bool
}
