//
//  SendQueuePlanner+FormLinks.swift
//  BelloHub
//

import Foundation

/// P6 (D230, canvas A28): a form, consent or health form she sent and the client has not answered calls for one
/// "Reminder to answer", due `FormLinkReminderRules.remindAfter` after she sent it, at the kind's time, while the
/// link still works. Opened or not, the same message: the line says which.
extension SendQueuePlanner {
    static func formReminders(_ input: Input, clients: [UUID: Client]) -> [SendQueueItem] {
        let calendar = input.calendar
        return input.formLinks.compactMap { link -> SendQueueItem? in
            guard let remindFrom = FormLinkReminderRules.remindFrom(link, now: input.now),
                  let client = clients[link.clientID], !client.isArchived else { return nil }
            let due = placed(.formReminder, on: remindFrom, input: input)
            let window = expiry(of: .formReminder, due: due, about: due, calendar: calendar) ?? link.expiresAt
            var item = SendQueueItem(
                kind: .formReminder, client: client, occurrence: MessageOccurrence.formReminder(linkID: link.id),
                due: due, expires: min(window, link.expiresAt), countsChatsSince: link.sharedAt ?? link.createdAt
            )
            item.formLink = link
            return item
        }
    }
}
