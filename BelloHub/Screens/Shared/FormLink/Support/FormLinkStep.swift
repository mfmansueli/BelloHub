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
        case waiting
        case answered
        case expired
    }

    let kind: Kind
    /// When it happened; nil for "waiting", which has not.
    let date: Date?

    var id: String {
        switch kind {
        case .created: "created"
        case .shared: "shared"
        case .waiting: "waiting"
        case .answered: "answered"
        case .expired: "expired"
        }
    }

    /// The honest history of a link (the prototype's states): what she did and what came back, nothing the app cannot
    /// know (delivered, read).
    static func steps(for link: FormLink, now: Date) -> [FormLinkStep] {
        var steps = [FormLinkStep(kind: .created, date: link.createdAt)]
        if let sharedAt = link.sharedAt {
            steps.append(FormLinkStep(kind: .shared(link.sharedVia ?? .shareSheet), date: sharedAt))
        }
        switch FormLinkRules.state(of: link, now: now) {
        case .answered: steps.append(FormLinkStep(kind: .answered, date: link.answeredAt))
        case .expired: steps.append(FormLinkStep(kind: .expired, date: link.expiresAt))
        case .created, .shared: steps.append(FormLinkStep(kind: .waiting, date: nil))
        }
        return steps
    }
}
