//
//  FormSendViewModel+Derived.swift
//  BelloHub
//

import Foundation

/// What the send sheet reads from its state: the link on the status, whether a link can be made, and what is said.
extension FormSendViewModel {
    /// The link on the status, as the service has it now (shared, answered); or the one on its way to her chat, whose
    /// message, address and share it is while the list stays on screen (D220).
    var link: FormLink? {
        guard case .link(let id) = phase else { return sendingLinkID.flatMap(links.link(id:)) }
        return links.link(id: id)
    }

    var linkState: FormLinkState? {
        link.map(links.state(of:))
    }
    var steps: [FormLinkStep] {
        link.map { FormLinkStep.steps(for: $0, now: now()) } ?? []
    }

    /// "Create link" does something: a form is chosen and nothing she must fix first is in the way.
    var canCreateLink: Bool {
        guard selected != nil, client != nil else { return false }
        switch problem {
        case .pageNotOnline, .noHealthForm: return false
        case .offline, .other, nil: return true
        }
    }

    /// Said only when her forms were read: otherwise the form may well be there.
    var isFormNotOffered: Bool { unofferedID != nil && !formsFailed }

    /// The request to turn it off waits because the iPhone cannot reach the server.
    var isOffline: Bool { links.isOffline }

    var currentDate: Date { now() }

    /// Whether this client already has an open link of the chosen form (the picker marks them).
    func hasOpenLink(_ clientID: UUID) -> Bool {
        guard let target = selected?.target else { return false }
        return links.openLink(for: clientID, target: target) != nil
    }
}
