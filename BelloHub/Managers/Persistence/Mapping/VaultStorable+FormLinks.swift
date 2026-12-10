//
//  VaultStorable+FormLinks.swift
//  BelloHub
//

import Foundation

extension FormLink: VaultStorable {
    static var kind: VaultKind { .formLink }

    /// Which form, when and in what state are hers to sort by; nothing the client said is here.
    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: target.formID, dateA: createdAt, dateB: answeredAt)
    }
}

extension FormResponse: VaultStorable {
    static var kind: VaultKind { .formResponse }
    /// What the client answered is client data: sealed field by field like a health form's answers; her note and
    /// the field values she copied into the record from it too (FORMS-C), and what she filled in for her own block
    /// of the form (D214).
    static var sensitiveKeys: Set<String> { ["answers", "note", "fieldUpdates", "officeAnswers"] }

    var index: VaultIndex {
        VaultIndex(ownerID: clientID, secondaryID: formID, dateA: receivedAt, dateB: reviewedAt, textKey: sourceItemID)
    }
}
