//
//  FormLinkStep.swift
//  BelloHub
//

import Foundation

/// One line of a link's history on its status sheet: made, shared, then waiting, answered or expired (D132).
struct FormLinkStep: Identifiable, Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        case created
        case shared(FormLinkChannel)
        /// The client opened the link (P6, D230): the server's time, nothing else.
        case opened
        /// Made and not sent yet: what is missing is hers.
        case notSent
        case waiting
        case answered
        case expired
        /// She asked to turn it off.
        case cancelRequested
        /// The request has not reached the server: the link may still open.
        case waitingToEnd
        /// The server confirmed that it no longer opens.
        case ended
        /// The same, after an answer that came first.
        case closed
    }

    let kind: Kind
    /// When it happened; nil for what has not.
    let date: Date?

    var id: String {
        switch kind {
        case .created: "created"
        case .shared(.copy): "copied"
        case .shared: "shared"
        case .opened: "opened"
        case .notSent: "notSent"
        case .waiting: "waiting"
        case .answered: "answered"
        case .expired: "expired"
        case .cancelRequested: "cancelRequested"
        case .waitingToEnd: "waitingToEnd"
        case .ended: "ended"
        case .closed: "closed"
        }
    }

    /// Something that has not happened yet.
    var isAhead: Bool { kind == .notSent || kind == .waiting || kind == .waitingToEnd }

    /// The honest history of a link (the prototype's states): what she did and what came back, nothing the app cannot
    /// know (delivered, read).
    static func steps(for link: FormLink, now: Date) -> [FormLinkStep] {
        var steps = [FormLinkStep(kind: .created, date: link.createdAt)]
        if let sharedAt = link.sharedAt {
            steps.append(FormLinkStep(kind: .shared(link.sharedVia ?? .shareSheet), date: sharedAt))
        }
        if let openedAt = link.openedAt {
            steps.append(FormLinkStep(kind: .opened, date: openedAt))
        }
        switch FormLinkRules.state(of: link, now: now) {
        case .created:
            steps += [FormLinkStep(kind: .notSent, date: nil), FormLinkStep(kind: .waiting, date: nil)]
        case .copied, .shared:
            steps.append(FormLinkStep(kind: .waiting, date: nil))
        case .answered:
            return answeredSteps(link, before: steps)
        case .expired:
            steps.append(FormLinkStep(kind: .expired, date: link.expiresAt))
        case .ending:
            return [
                FormLinkStep(kind: .cancelRequested, date: link.cancelRequestedAt),
                FormLinkStep(kind: .waitingToEnd, date: nil)
            ]
        case .ended:
            steps.append(FormLinkStep(kind: .ended, date: link.cancelledAt))
        }
        return steps
    }

    /// The answer, and when she had asked to turn the link off, what happened around it.
    private static func answeredSteps(_ link: FormLink, before steps: [FormLinkStep]) -> [FormLinkStep] {
        let answered = FormLinkStep(kind: .answered, date: link.answeredAt)
        guard let asked = link.cancelRequestedAt else { return steps + [answered] }
        let ended = link.cancelledAt.map { [FormLinkStep(kind: .closed, date: $0)] } ?? []
        return [FormLinkStep(kind: .cancelRequested, date: asked), answered] + ended
    }
}
