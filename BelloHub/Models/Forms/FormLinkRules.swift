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
        if now >= link.expiresAt { return .expired }
        return link.sharedAt == nil ? .created : .shared
    }

    /// The link the record shows as waiting ("Link compartilhado · ainda sem resposta"): the newest open one of the
    /// client. Nil when none waits.
    static func waitingLink(for clientID: UUID, among links: [FormLink], now: Date) -> FormLink? {
        links.filter { $0.clientID == clientID && state(of: $0, now: now).isOpen }
            .max { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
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

    /// Records her share: the first share time stays (the sheet says when it was first shared), the channel is the
    /// latest one she used.
    static func shared(_ link: FormLink, via channel: FormLinkChannel, now: Date) -> FormLink {
        var shared = link
        shared.sharedAt = link.sharedAt ?? now
        shared.sharedVia = channel
        return shared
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
