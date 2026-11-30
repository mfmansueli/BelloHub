//
//  ClientNewsItem.swift
//  BelloHub
//

import Foundation

/// Something a client sent that she has not looked at yet: what the record's one "Para ver" line counts and what the
/// History puts first (D128). Ids and a time only; what it says stays where it lives (the sealed mailbox in memory, or
/// the vault).
struct ClientNewsItem: Identifiable, Hashable, Sendable {
    enum Kind: String, Hashable, Sendable, CaseIterable {
        /// A check-in waiting in Alerts for her to keep it or delete it.
        case checkin
        /// A health form that arrived and was written into the record, not opened yet.
        case healthForm
        /// An answer to one of her own forms (FORMS-C fills these through `ClientNews.items(answers:)`).
        case formAnswer
    }

    /// Where opening it goes.
    enum Target: Hashable, Sendable {
        /// The check-in's card in Alerts, where she keeps it in the record or deletes it.
        case mailboxItem(id: String)
        /// The health form's answers; `importID` is the mailbox item to mark seen.
        case healthForm(importID: String, formID: UUID)
        /// An answer to one of her forms, opened for review (FORMS-C).
        case formAnswer(id: UUID)
    }

    let id: String
    let kind: Kind
    /// When the client sent it.
    let at: Date
    let target: Target
}
