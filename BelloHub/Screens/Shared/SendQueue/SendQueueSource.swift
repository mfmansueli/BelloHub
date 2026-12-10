//
//  SendQueueSource.swift
//  BelloHub
//

import Foundation

/// Where Alerts, "See all", "One by one" and the notifications get the one `SendQueue` (D176): the digest's visits,
/// clients, services, blocks and plans, her hours and prefs, the chats opened lately and the reaction notes, and what
/// she decided, put through the pure rule at the moment the screen asks. Reading the services' properties inside the
/// call keeps the SwiftUI bodies in step with the vault.
@MainActor
struct SendQueueSource {
    let digest: AgendaDigestSource
    let followUps: FollowUpQueueService
    let queue: SendQueueService
    /// Her form links (P6), for "Reminder to answer"; nil leaves them out.
    var formLinks: FormLinkService?

    var calendar: Calendar { digest.days.calendar }

    var workdays: SendQueueWorkdays {
        SendQueueWorkdays(
            availability: digest.bookingSetup.availability.inTimeZone(calendar.timeZone),
            blocks: digest.service.blocks, calendar: calendar
        )
    }

    func make(now: Date) -> SendQueue {
        let service = digest.service
        return SendQueuePlanner.make(SendQueuePlanner.Input(
            appointments: service.appointments, clients: service.clients, services: service.services,
            recordMarks: service.recordMarks, plans: service.sessionPlans, reactionNotes: followUps.openFollowUps,
            formLinks: formLinks?.links ?? [], photoPlans: queue.photoPlans,
            messageLogs: followUps.messageLogs, decisions: queue.decisions, optOuts: queue.optOuts,
            prefs: digest.prefs.load(), workdays: workdays, now: now, calendar: calendar
        ))
    }

    /// The notices of the coming days; nil until the visits arrived, so the old "Reminders ready" stays meanwhile.
    func notices(now: Date) -> [SendQueueNotices.Notice]? {
        guard !digest.service.isLoading else { return nil }
        return SendQueueNotices.plan(make(now: now), now: now, workdays: workdays)
    }
}
