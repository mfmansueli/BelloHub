//
//  FormLinkStep+Words.swift
//  BelloHub
//

import Foundation

/// How each step shows: its picture and its line. The detail under it needs the client and the clock, so it is the
/// list's (`FormLinkStepsList`).
extension FormLinkStep {
    var icon: Icon {
        switch kind {
        case .created: .link
        case .shared(.copy): .copy
        case .shared, .notSent: .share
        case .waiting, .waitingToEnd: .clock
        case .answered: .checkCircle
        case .expired: .alert
        case .cancelRequested, .ended: .close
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
