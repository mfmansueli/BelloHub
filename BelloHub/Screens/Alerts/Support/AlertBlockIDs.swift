//
//  AlertBlockIDs.swift
//  BelloHub
//

import Foundation

/// The identities of the rows of Alerts, in order, for `motionRows`: a request she answers or a check-in she handles
/// leaves where she can see it, and a new one enters from above (docs/09-MOTION.md section 3.10). Pure.
enum AlertBlockIDs {
    static func make(
        list: AlertsList, inbox: InboxAlerts, mailbox: MailboxAlerts, records: RecordPending = .empty,
        sendQueue: SendQueue = .empty, toClose: [Appointment] = [], attention: BookingAttentionAlerts = .empty,
        activity: BookingActivity = .empty,
        attempts: [BookingAttemptAlert] = [], identities: [String] = [], answers: [UUID] = []
    ) -> [String] {
        // D176: the send queue sits on top; its rows enter and leave as she sends.
        var ids: [String] = sendQueue.now.prefix(SendQueueAlertsSection.rowLimit).map { "sendQueue.\($0.id)" }
        // P6 (F12): the answers to review lead the notices; each leaves as she opens it.
        ids += answers.map { "answer.\($0.uuidString)" }
        ids += attention.refusedMoves.map { "moveRefused.\($0.id.uuidString)" }
        ids += attention.overlaps.map { "overlap.\($0.id)" }
        ids += inbox.bookingRequests.map { "request.\($0.id)" }
        ids += inbox.reschedules.map { "reschedule.\($0.id)" }
        ids += inbox.suggestions.map { "suggestion.\($0.id)" }
        if inbox.waitingCount > 0 { ids.append("waitlist") }
        ids += identities.map { "identity.\($0)" }
        ids += activity.items.map { "activity.\($0.id)" }
        ids += attempts.map { "attempt.\($0.id)" }
        if mailbox.importedCount > 0 { ids.append("imported") }
        ids += mailbox.items.map { "mailbox.\($0.id)" }
        ids += mailbox.photos.map { "photo.\($0.id)" }
        ids += toClose.map { "toClose.\($0.id.uuidString)" }
        ids += records.items.map { "records.\($0.id)" }
        if let visit = list.upcomingVisit { ids.append("upcoming.\(visit.id.uuidString)") }
        return ids
    }
}
