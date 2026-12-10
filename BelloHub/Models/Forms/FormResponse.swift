//
//  FormResponse.swift
//  BelloHub
//

import Foundation

/// One answer a client sent to one version of one of her forms, through an individual link (D132). Kept in the vault
/// with the client, the answers sealed (`sensitiveKeys`). Always read, scored and shown against the version it was
/// given on (`formID` + `version`); the client never saw points or results, and FORMS-C shows them to her alone.
struct FormResponse: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var clientID: UUID
    var formID: UUID
    var version: Int
    var answers: [FormAnswer]
    /// The link it came through.
    var linkID: UUID?
    /// The mailbox item it was opened from: the same item filed twice (a retry after a failed acknowledgement) stays
    /// one answer.
    var sourceItemID: String
    /// The language the client answered in.
    var localeID: String?
    var submittedAt: Date
    var receivedAt: Date
    /// When she reviewed it (FORMS-C). Nil means new: the record shows it under "Para ver" and the timeline says
    /// "Nova resposta".
    var reviewedAt: Date?
    /// Her note on this answer (FORMS-C). Only she sees it; sealed with the answers.
    var note: String?
    /// What she decided when she reviewed it: keep it in the history only, or update a record field from it.
    var decision: FormReviewDecision?
    /// The record fields she updated from this answer, each with what it said before: the trail of the change
    /// ("What changed in your records" reads it). Sealed: it holds what the client's record says.
    var fieldUpdates: [FormFieldUpdate]?
    /// What she filled in herself for the form's block only the professional fills ("For office use", form import
    /// fidelity C6; D214): kept in her record with the answer, sealed, never published and never sent to the client.
    var officeAnswers: [FormAnswer]?

    init(
        id: UUID = UUID(), clientID: UUID, formID: UUID, version: Int, answers: [FormAnswer], linkID: UUID?,
        sourceItemID: String, localeID: String? = nil, submittedAt: Date, receivedAt: Date, reviewedAt: Date? = nil,
        note: String? = nil, decision: FormReviewDecision? = nil, fieldUpdates: [FormFieldUpdate]? = nil,
        officeAnswers: [FormAnswer]? = nil
    ) {
        self.id = id
        self.clientID = clientID
        self.formID = formID
        self.version = version
        self.answers = answers
        self.linkID = linkID
        self.sourceItemID = sourceItemID
        self.localeID = localeID
        self.submittedAt = submittedAt
        self.receivedAt = receivedAt
        self.reviewedAt = reviewedAt
        self.note = note
        self.decision = decision
        self.fieldUpdates = fieldUpdates
        self.officeAnswers = officeAnswers
    }

    var isNew: Bool { reviewedAt == nil }
}
