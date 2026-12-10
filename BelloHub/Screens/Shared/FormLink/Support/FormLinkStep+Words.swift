//
//  FormLinkStep+Words.swift
//  BelloHub
//

import Foundation

/// How each step shows: its circle and its line. The detail under it needs the client and the clock, so it is the
/// list's (`FormLinkStepsList`).
extension FormLinkStep {
    /// Done is filled in the forms' color, what is waited for now is the orange dot; what comes later is hollow and
    /// what stopped is quiet.
    enum Mark {
        case done
        case current
        case later
        case stopped

        var dot: TimelineDot {
            switch self {
            case .done: .area(.forms)
            case .current: .open
            case .later: .hollow
            case .stopped: .quiet
            }
        }
    }

    func mark(isNext: Bool) -> Mark {
        switch kind {
        case .created, .shared, .opened, .answered, .cancelRequested: .done
        case .notSent, .waiting, .waitingToEnd: isNext ? .current : .later
        case .expired: .later
        case .ended, .closed: .stopped
        }
    }

    var title: LocalizedStringResource {
        switch kind {
        case .shared(let channel): Self.title(of: channel)
        case .created: "formLink.step.created"
        case .opened: LocalizedStringResource("formLink.step.opened", defaultValue: "Opened by the client")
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
        case .sms: "formLink.step.shared.sms"
        case .copy: "formLink.step.shared.copy"
        case .shareSheet: "formLink.step.shared"
        }
    }
}
