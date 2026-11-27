//
//  BookingSyncService+Seen.swift
//  BelloHub
//

import Foundation

/// What she has looked at: a booking's last change and a paused client's try leave the "new" lists (and the badge)
/// until they change again. Kept in the per-user cache through `changeSnapshot`.
extension BookingSyncService {
    /// She looked at a booking's last change: it leaves the "new" list.
    func markSeen(bookingID: String) {
        guard let booking = snapshot.booking(id: bookingID) else { return }
        changeSnapshot { $0.seenUpdates[bookingID] = booking.updatedAt }
    }

    /// Every change leaves the "new" list. Returns what the seen marks were before, so Alerts' Undo can put them back
    /// (TS-04, I18); local marks only, the server never knew.
    @discardableResult
    func markAllSeen() -> [String: Date?] {
        var before: [String: Date?] = [:]
        changeSnapshot { snapshot in
            for booking in snapshot.bookings {
                before[booking.id] = snapshot.seenUpdates[booking.id]
                snapshot.seenUpdates[booking.id] = booking.updatedAt
            }
        }
        return before
    }

    /// Puts back the seen marks `markAllSeen` returned: the changes she had not seen are new again.
    func restoreSeen(_ before: [String: Date?]) {
        changeSnapshot { snapshot in
            for (id, seen) in before { snapshot.seenUpdates[id] = seen }
        }
    }

    /// She looked at a paused client's try (JOURNEY-07): it leaves Alerts until the client tries again.
    func markAttemptSeen(id: String) {
        guard let attempt = snapshot.attempts.first(where: { $0.id == id }) else { return }
        changeSnapshot { $0.seenUpdates[InboxSnapshot.attemptSeenKey(id)] = attempt.lastAt }
    }
}
