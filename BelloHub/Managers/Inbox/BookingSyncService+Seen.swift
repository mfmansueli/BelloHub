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

    func markAllSeen() {
        changeSnapshot { snapshot in
            for booking in snapshot.bookings { snapshot.seenUpdates[booking.id] = booking.updatedAt }
        }
    }

    /// She looked at a paused client's try (JOURNEY-07): it leaves Alerts until the client tries again.
    func markAttemptSeen(id: String) {
        guard let attempt = snapshot.attempts.first(where: { $0.id == id }) else { return }
        changeSnapshot { $0.seenUpdates[InboxSnapshot.attemptSeenKey(id)] = attempt.lastAt }
    }
}
