//
//  FormLinkReminderRules.swift
//  BelloHub
//

import Foundation

/// When a sent link calls for a reminder (P6, D230, canvas A28 "Lembrar depois de 2 dias"). No IO.
enum FormLinkReminderRules {
    /// A link waits this long after she sent it before the queue suggests a reminder.
    static let remindAfter: TimeInterval = 2 * 86_400

    /// The day from which the reminder is due, or nil when none is: only a link she sent (shared or copied) that still
    /// works and was not answered. The reminder itself never moves the link's end (30 days, D132).
    static func remindFrom(_ link: FormLink, now: Date) -> Date? {
        guard !link.isPending, let sharedAt = link.sharedAt else { return nil }
        switch FormLinkRules.state(of: link, now: now) {
        case .copied, .shared:
            let from = sharedAt.addingTimeInterval(remindAfter)
            return from < link.expiresAt ? from : nil
        case .created, .answered, .expired, .ending, .ended:
            return nil
        }
    }
}
