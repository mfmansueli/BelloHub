//
//  AlertsBadge.swift
//  BelloHub
//

import Foundation

/// The number on the Alerts tab (HOME-INBOX-17, HOME-03): what waits for her there, from the booking site (requests,
/// reschedule requests, refused moves, overlaps and new booking activity) and from her clients' sealed messages
/// (check-ins and data requests to handle, health forms waiting for her to choose the client, items to ask again).
/// Pure.
enum AlertsBadge {
    static func count(
        snapshot: InboxSnapshot, refusedMoves: Int, conflicts: Int, mailboxItems: Int = 0, now: Date
    ) -> Int {
        let activity = BookingActivity.make(changes: snapshot.unseenChanges, visitIDs: [:], now: now)
        return snapshot.pendingRequests.count + snapshot.pendingReschedules.count + refusedMoves + conflicts
            + activity.count + mailboxItems
    }

    /// The mailbox items that wait for her answer on Alerts: every message until she marks it handled and every item
    /// that did not open or match (a health form waits there for her to choose its client). An imported form she has
    /// not opened is no task: it is already in the record.
    static func mailboxItems(messages: [MailboxMessage], undecryptable: [UndecryptableItem]) -> Int {
        messages.count + undecryptable.count
    }
}
