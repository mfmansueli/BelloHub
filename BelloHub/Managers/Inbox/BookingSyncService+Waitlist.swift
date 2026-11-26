//
//  BookingSyncService+Waitlist.swift
//  BelloHub
//

import Foundation

/// Her own changes to the waitlist (2.9). Offers need the server at once (+Offers); a removal goes through the queue.
extension BookingSyncService {
    /// Takes the person off the waitlist here at once and on the server through the queue. `onRefused` hears it when
    /// the server refuses the removal for good (the person comes back with the next sync), so 2.9 says so instead of
    /// the request screens' error line (TS-04, I15).
    func removeWaitlistEntry(id: String, onRefused: (@MainActor (BookingRepositoryError) -> Void)? = nil) {
        changeSnapshot { $0.waitlist.removeAll { $0.id == id } }
        let action = queue.enqueue(.removeWaitlistEntry(waitlistId: id))
        if let onRefused { refusalHandlers[action.id] = onRefused }
    }
}
