//
//  FormLinkRules.swift
//  BelloHub
//

import Foundation

/// The rules of individual form links (D132), with no IO: one owner each.
enum FormLinkRules {
    /// A link works for 30 days, the sealed mailbox's own lifetime: an answer sent on the last day still waits for
    /// her phone as long as any other item. The server enforces the same `expiresAt`; this is only for display.
    static let lifetime: TimeInterval = 30 * 86_400

    static func expiry(createdAt: Date) -> Date {
        createdAt.addingTimeInterval(lifetime)
    }

    static func state(of link: FormLink, now: Date) -> FormLinkState {
        if link.answeredAt != nil { return .answered }
        if link.cancelledAt != nil { return .ended }
        if now >= link.expiresAt { return .expired }
        if link.cancelRequestedAt != nil { return .ending }
        guard link.sharedAt != nil else { return .created }
        return link.sharedVia == .copy ? .copied : .shared
    }

    /// The open link already made for this client and this form version, so "Create link" never makes a second one
    /// for the same answer: the sheet shows the existing one instead.
    static func openLink(for clientID: UUID, target: FormLinkTarget, among links: [FormLink], now: Date) -> FormLink? {
        links.filter { $0.clientID == clientID && $0.target == target && state(of: $0, now: now).isOpen }
            .max { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }

    /// Whether a link can be made for `target` on her plan: her own forms need Pro to send (D121), the health form
    /// never does. A link already made keeps working when Pro ends (it is never revoked).
    static func needsPro(_ target: FormLinkTarget, access: FormsAccess) -> Bool {
        switch target {
        case .health: false
        case .custom: !access.canSend
        }
    }

    /// Whether a version of hers can go out by link: a form of questions needs a question, a consent its words
    /// (D188 G). An archived form is still published for a link already made, so this is about content only.
    static func canPublish(_ form: CustomForm) -> Bool {
        switch form.kind {
        case .questions: !form.questions.isEmpty
        case .consent: PublicConsent(form) != nil
        }
    }

    /// When each consent link of this client still waits for its signature was made (Before you start, D188 10.7).
    static func consentLinksWaiting(for clientID: UUID, among links: [FormLink], now: Date) -> [Date] {
        links.filter { $0.clientID == clientID && $0.isConsent && !$0.isPending && state(of: $0, now: now).isOpen }
            .map(\.createdAt)
    }

    /// How long a link whose creation was never confirmed is kept to be retried. After that the server is asked to
    /// forget it: nobody ever had its address.
    static let pendingLifetime: TimeInterval = 86_400

    /// The unconfirmed link already started for this client and form version: the retry asks for the same id.
    static func pendingLink(
        for clientID: UUID, target: FormLinkTarget, among links: [FormLink], now: Date
    ) -> FormLink? {
        links.filter {
            $0.clientID == clientID && $0.target == target && isRetryable($0, now: now)
        }
        .min { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }

    /// Whether an unconfirmed link can still be retried (`pendingLifetime`).
    static func isRetryable(_ link: FormLink, now: Date) -> Bool {
        guard let since = link.pendingSince else { return false }
        return now.timeIntervalSince(since) < pendingLifetime
    }

    /// Records her share: the first share time stays (the sheet says when it was first shared), the channel is the
    /// latest one she used. Copying after a share keeps "shared": what she already did is not undone by a copy.
    static func shared(_ link: FormLink, via channel: FormLinkChannel, now: Date) -> FormLink {
        var shared = link
        if channel == .copy, link.sharedAt != nil, link.sharedVia != .copy { return link }
        shared.sharedAt = link.sharedAt ?? now
        shared.sharedVia = channel
        return shared
    }

    /// She asked to turn the link off. One answered, expired or already asked for stays as it is.
    static func cancelRequested(_ link: FormLink, now: Date) -> FormLink {
        guard state(of: link, now: now).isOpen else { return link }
        var ending = link
        ending.cancelRequestedAt = now
        return ending
    }

    /// The server confirmed that the link no longer opens.
    static func cancelled(_ link: FormLink, at date: Date) -> FormLink {
        guard link.cancelRequestedAt != nil, link.cancelledAt == nil else { return link }
        var ended = link
        ended.cancelledAt = date
        return ended
    }

    /// She asked to turn it off and the server has not confirmed: the request must be sent (again).
    static func awaitsCancellation(_ link: FormLink, now: Date) -> Bool {
        link.cancelRequestedAt != nil && link.cancelledAt == nil && link.answeredAt == nil && now < link.expiresAt
    }

    /// What is stored when `link` is written over `stored`: whatever was already known stays known, so a copy read
    /// before the answer arrived (or on her other iPhone) can never take the answer, a confirmed creation or a
    /// confirmed end back.
    static func merged(_ link: FormLink, over stored: FormLink) -> FormLink {
        var merged = link
        merged.clientID = stored.clientID
        merged.publishedDetails = stored.publishedDetails ?? link.publishedDetails
        merged.pendingSince = stored.pendingSince == nil ? nil : link.pendingSince
        merged.sharedAt = earliest(stored.sharedAt, link.sharedAt)
        merged.sharedVia = link.sharedVia ?? stored.sharedVia
        if stored.answeredAt != nil {
            merged.answeredAt = stored.answeredAt
            merged.answerID = stored.answerID
        }
        merged.cancelRequestedAt = earliest(stored.cancelRequestedAt, link.cancelRequestedAt)
        merged.cancelledAt = earliest(stored.cancelledAt, link.cancelledAt)
        merged.openedAt = earliest(stored.openedAt, link.openedAt)
        return merged
    }

    /// Records when the client first opened the link (P6, D230): the earliest time known wins, so a later reading never
    /// moves it.
    static func opened(_ link: FormLink, at date: Date) -> FormLink {
        guard link.openedAt.map({ date < $0 }) ?? true else { return link }
        var opened = link
        opened.openedAt = date
        return opened
    }

    /// At most this many links in one `getFormLinkOpens` call (the server's `FORM_LINK_OPENS_PER_CALL`).
    static let openingsPerCall = 100

    /// The links worth asking the server whether they were opened: confirmed, not answered and still open, and not
    /// known to be opened already (an opening never changes once read).
    static func awaitingOpening(_ links: [FormLink], now: Date) -> [FormLink] {
        links.filter { !$0.isPending && $0.openedAt == nil && $0.sharedAt != nil && state(of: $0, now: now).isOpen }
    }

    private static func earliest(_ first: Date?, _ second: Date?) -> Date? {
        guard let first, let second else { return first ?? second }
        return min(first, second)
    }

    /// Records the answer the link brought. A second answer never replaces the first (the server accepts only one).
    static func answered(_ link: FormLink, answerID: UUID, at date: Date) -> FormLink {
        guard link.answeredAt == nil else { return link }
        var answered = link
        answered.answeredAt = date
        answered.answerID = answerID
        return answered
    }
}
