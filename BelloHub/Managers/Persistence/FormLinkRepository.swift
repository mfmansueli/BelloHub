//
//  FormLinkRepository.swift
//  BelloHub
//

import Foundation

/// Her individual form links and the answers they brought (D132). Composed into `ClientRecordRepository` like the
/// other focused protocols; both belong to a client, so they go with her data on deletion and move with a merge.
protocol FormLinkRepository: Sendable {
    /// Every link she made, any client, oldest first.
    func formLinks() async throws -> [FormLink]
    /// Keeps the link. Over a stored one, what was already known stays (`FormLinkRules.merged`): an older copy never
    /// takes back the answer it brought.
    func save(_ link: FormLink) async throws
    /// Removes a link that never became one (the server refused it, or it was never confirmed). A link she turned off
    /// is kept as ended instead. Deleting one that is gone is a no-op.
    func deleteFormLink(id: UUID) async throws

    /// A client's answers, newest first.
    func formResponses(for clientID: UUID) async throws -> [FormResponse]
    /// The answers she has not reviewed yet, any client, newest first ("Para ver").
    func newFormResponses() async throws -> [FormResponse]
    /// Every answer to one of her forms, any version and client, newest first.
    func formResponses(toForm formID: UUID) async throws -> [FormResponse]
    /// Keeps an answer opened from the mailbox. False when the same mailbox item was already kept (a retry after a
    /// failed acknowledgement): nothing changes then.
    @discardableResult
    func importFormResponse(_ response: FormResponse) async throws -> Bool
    /// Updates a kept answer she edited as `base` (review, note, decision), and returns it as stored. Merged with what
    /// is stored now (`FormReviewRules.merged`), so an answer loaded earlier never overwrites a newer review. The
    /// answers themselves are never rewritten.
    @discardableResult
    func update(_ response: FormResponse, basedOn base: FormResponse) async throws -> FormResponse
    /// Writes one of the client's fields and records the change on the answer, in one write: both or neither. The
    /// same `operationID` again changes nothing. Throws `FormFieldUpdateError.changedMeanwhile` when the field no
    /// longer says what she saw.
    func apply(_ update: FormFieldUpdate, clientID: UUID, responseID: UUID) async throws -> FormFieldUpdateOutcome
    /// Answers received per form, every version and client together (the library's counts, FORMS-A). Counted without
    /// opening them, so one that cannot be read is still counted.
    func formResponseCounts() async throws -> [UUID: Int]
}
