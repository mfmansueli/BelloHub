//
//  AlertsBadge.swift
//  BelloHub
//

import Foundation

/// The number on the Alerts tab (HOME-INBOX-17, HOME-03): what waits for her there, from the booking site (requests,
/// reschedule requests, refused moves, overlaps and new booking activity) and from her clients' sealed messages
/// (check-ins and data requests to handle, health forms waiting for her to choose the client, items to ask again),
/// and from her own day (JOURNEY-04: visits to close and records still owed, the same lists Alerts shows). Pure.
enum AlertsBadge {
    static func count(
        snapshot: InboxSnapshot, refusedMoves: Int, conflicts: Int, mailboxItems: Int = 0, dayItems: Int = 0, now: Date
    ) -> Int {
        let activity = BookingActivity.make(changes: snapshot.unseenChanges, visitIDs: [:], now: now)
        return snapshot.pendingRequests.count + snapshot.pendingReschedules.count + refusedMoves + conflicts
            + activity.count + snapshot.unseenAttempts.count + mailboxItems + dayItems
    }

    /// The visits to close and the records still owed, as Alerts lists them (`VisitsToClose`, `RecordPending`).
    static func dayItems(
        appointments: [Appointment], marks: [RecordMark], clients: [Client], now: Date, calendar: Calendar
    ) -> Int {
        VisitsToClose.make(appointments: appointments, clients: clients, now: now, calendar: calendar).count
            + RecordPending.make(
                appointments: appointments, marks: marks, clients: clients, now: now, calendar: calendar
            ).items.count
    }

    /// The mailbox items that wait for her answer on Alerts: every message until she marks it handled and every item
    /// that did not open or match (a health form waits there for her to choose its client). An imported form she has
    /// not opened is no task: it is already in the record.
    static func mailboxItems(messages: [MailboxMessage], undecryptable: [UndecryptableItem]) -> Int {
        messages.count + undecryptable.count
    }
}
