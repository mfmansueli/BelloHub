//
//  FormLink.swift
//  BelloHub
//

import Foundation

/// One individual link she made for one client and one form version (D132). The server keeps only the token's hash and
/// the published questions; **which client it is for lives only here**, in her vault. The URL is not stored: the
/// server derives it again from the id (`createFormLink` is idempotent), so "share again" asks for it.
struct FormLink: Identifiable, Hashable, Codable, Sendable {
    /// The link id the server knows (lowercased in requests).
    let id: UUID
    var clientID: UUID
    var target: FormLinkTarget
    /// The form's title when the link was made (empty for the health form, whose name is the app's), so the status
    /// sheet can name it even if she renames the form later.
    var title: String
    var questionCount: Int
    var createdAt: Date
    var expiresAt: Date
    var sharedAt: Date?
    var sharedVia: FormLinkChannel?
    var answeredAt: Date?
    /// The answer it brought (`FormResponse.id`, or the health form's id).
    var answerID: UUID?

    init(
        id: UUID = UUID(), clientID: UUID, target: FormLinkTarget, title: String, questionCount: Int, createdAt: Date,
        expiresAt: Date, sharedAt: Date? = nil, sharedVia: FormLinkChannel? = nil, answeredAt: Date? = nil,
        answerID: UUID? = nil
    ) {
        self.id = id
        self.clientID = clientID
        self.target = target
        self.title = title
        self.questionCount = questionCount
        self.createdAt = createdAt
        self.expiresAt = expiresAt
        self.sharedAt = sharedAt
        self.sharedVia = sharedVia
        self.answeredAt = answeredAt
        self.answerID = answerID
    }

    /// The id as the server and the sealed payload write it.
    var wireID: String { id.uuidString.lowercased() }
}
