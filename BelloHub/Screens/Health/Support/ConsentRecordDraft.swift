//
//  ConsentRecordDraft.swift
//  BelloHub
//

import Foundation

/// What the professional has entered in the consent sheet, before anything is saved. Nothing in it reaches a log or
/// the network: it becomes a sealed `ConsentRecord` only when she saves.
struct ConsentRecordDraft: Equatable, Sendable {
    var kind = ConsentKind.treatment
    var label = ""
    var isSigned = true
    /// The day it was signed; shown and stored only while `isSigned` is on.
    var signedAt: Date
    var note = ""
    var document: ConsentDocument?
    /// The visit the document belongs to, if she tied it to one.
    var recordID: UUID?
    /// Which of her consents this paper is (A21b, #2) and its version then: tied to one, the paper counts as signed in
    /// "Before you start" (`BeforeVisitCare`) like a signature by link or here.
    var consentFormID: UUID?
    var textVersion: Int?

    init(kind: ConsentKind = .treatment, signedAt: Date) {
        self.kind = kind
        self.signedAt = signedAt
    }
}
