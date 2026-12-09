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
    /// The description as published with the link. The server keeps the form as it was first sent and refuses another
    /// one under the same id, so a title or description corrected later must not change what the link asks for.
    /// Nil for a link made before this was kept.
    var publishedDetails: String?
    /// Set while the server has not confirmed the link: the id is kept before the request, so a timeout, a retry or a
    /// relaunch asks for the same link again instead of making a second one. Nil once confirmed.
    var pendingSince: Date?
    /// She asked to turn the link off. Until `cancelledAt` the server may still open it.
    var cancelRequestedAt: Date?
    /// The server confirmed the link no longer opens. The link stays in her list as ended.
    var cancelledAt: Date?
    /// The appointment it was sent for (D188, H2.2), when she chose one: the page names it and the client's photos
    /// land in it. Nil for a link made without one, or before D188.
    var visit: FormLinkVisit?
    /// What her form was when the link was made: a consent (D188 G) or nil for questions and the health form, so the
    /// status and its answer open the right thing. An older app ignores the key.
    var formKind: CustomFormKind?
    /// When the client first opened the link, as the server recorded it (P6, D230, `getFormLinkOpens`): a time only.
    /// Nil until it is known, and for a link made before the server kept it.
    var openedAt: Date?

    init(
        id: UUID = UUID(), clientID: UUID, target: FormLinkTarget, title: String, questionCount: Int, createdAt: Date,
        expiresAt: Date, sharedAt: Date? = nil, sharedVia: FormLinkChannel? = nil, answeredAt: Date? = nil,
        answerID: UUID? = nil, publishedDetails: String? = nil, pendingSince: Date? = nil,
        cancelRequestedAt: Date? = nil, cancelledAt: Date? = nil, visit: FormLinkVisit? = nil,
        formKind: CustomFormKind? = nil, openedAt: Date? = nil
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
        self.publishedDetails = publishedDetails
        self.pendingSince = pendingSince
        self.cancelRequestedAt = cancelRequestedAt
        self.cancelledAt = cancelledAt
        self.visit = visit
        self.formKind = formKind
        self.openedAt = openedAt
    }

    /// The id as the server and the sealed payload write it.
    var wireID: String { id.uuidString.lowercased() }

    /// A consent to sign (D188 G): its answer is a signed consent record, not a form's answers.
    var isConsent: Bool { formKind == .consent }

    /// Asked for, never confirmed: it is not a link yet and no screen shows it.
    var isPending: Bool { pendingSince != nil }
}
