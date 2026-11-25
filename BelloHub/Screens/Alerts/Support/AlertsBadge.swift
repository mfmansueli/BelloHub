//
//  AlertsBadge.swift
//  BelloHub
//

import Foundation

/// The number on the Alerts tab (HOME-INBOX-17): what waits for her there from the booking site (requests, reschedule
/// requests, refused moves, overlaps and new booking activity). Pure.
enum AlertsBadge {
    static func count(snapshot: InboxSnapshot, refusedMoves: Int, conflicts: Int, now: Date) -> Int {
        let activity = BookingActivity.make(changes: snapshot.unseenChanges, visitIDs: [:], now: now)
        return snapshot.pendingRequests.count + snapshot.pendingReschedules.count + refusedMoves + conflicts
            + activity.count
    }
}
