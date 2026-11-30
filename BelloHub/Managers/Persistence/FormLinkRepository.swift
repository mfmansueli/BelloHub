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
    func save(_ link: FormLink) async throws
    /// She cancelled the link (the server forgets it too). Deleting one that is gone is a no-op.
    func deleteFormLink(id: UUID) async throws

    /// A client's answers, newest first.
    func formResponses(for clientID: UUID) async throws -> [FormResponse]
    /// The answers she has not reviewed yet, any client, newest first ("Para ver").
    func newFormResponses() async throws -> [FormResponse]
    /// Keeps an answer opened from the mailbox. False when the same mailbox item was already kept (a retry after a
    /// failed acknowledgement): nothing changes then.
    @discardableResult
    func importFormResponse(_ response: FormResponse) async throws -> Bool
    /// Updates a kept answer (FORMS-C marks it reviewed). The answers themselves are never rewritten.
    func update(_ response: FormResponse) async throws
    /// Answers received per form, every version and client together (the library's counts, FORMS-A).
    func formResponseCounts() async throws -> [UUID: Int]
}
