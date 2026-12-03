//
//  FormLinkStep+Words.swift
//  BelloHub
//

import Foundation

/// How each step shows: its circle and its line. The detail under it needs the client and the clock, so it is the
/// list's (`FormLinkStepsList`).
extension FormLinkStep {
    /// Done is a green check, what is waited for now an amber clock; what comes later or never came is neutral.
    enum Mark {
        case done
        case current
        case later
        case stopped
    }

    func mark(isNext: Bool) -> Mark {
        switch kind {
        case .created, .shared, .answered, .cancelRequested: .done
        case .notSent, .waiting, .waitingToEnd: isNext ? .current : .later
        case .expired: .later
        case .ended, .closed: .stopped
        }
    }

    var title: LocalizedStringResource {
        switch kind {
        case .shared(let channel): Self.title(of: channel)
        case .created: "formLink.step.created"
        case .notSent: "formLink.step.notSent"
        case .waiting: "formLink.step.waiting"
        case .answered: "formLink.step.answered"
        case .expired: "formLink.step.expired"
        case .cancelRequested: "formLink.step.cancelRequested"
        case .waitingToEnd: "formLink.step.waitingToEnd"
        case .ended: "formLink.step.ended"
        case .closed: "formLink.step.closed"
        }
    }

    private static func title(of channel: FormLinkChannel) -> LocalizedStringResource {
        switch channel {
        case .whatsApp: "formLink.step.shared.whatsApp"
        case .copy: "formLink.step.shared.copy"
        case .shareSheet: "formLink.step.shared"
        }
    }
}
