//
//  BookingSyncService+LinkVisits.swift
//  BelloHub
//

import Foundation

/// Her own changes to link visits on their way to the server, and the reads that keep every mirrored visit in step
/// with its booking (docs/agent-notes/fix-booking-status.md).
extension BookingSyncService {
    /// Bookings whose visit started up to this long ago are read (the server purges 7 days after the visit).
    static let lookBack: TimeInterval = 14 * 86_400
    /// At most this many visits whose booking left the list are looked up by id in one pass.
    static let lookUpLimit = 25

    // MARK: - Her changes to link visits

    /// Sends a change she made to a link visit to the server, through the queue (so it also leaves when the network
    /// comes back, and after a relaunch). Until the server took it, the sync leaves that booking alone.
    func linkVisitChanged(_ change: LinkVisitChange) {
        ledger.noteChange(of: change.bookingID)
        switch change {
        case .cancelled(let bookingID, let by):
            let action: OutboundAction.Kind = by == .client
                ? .cancelBookingForClient(bookingId: bookingID)
                : .cancelBookingByOwner(bookingId: bookingID)
            queue.enqueue(action)
        case .moved(let bookingID, let startsAt):
            queue.enqueue(.moveBookingByOwner(bookingId: bookingID, startsAt: startsAt))
        case .noShow, .noShowForgiven, .noShowUndone, .noShowCorrected:
            noShowChanged(change)
        case .clientConfirmed(let bookingID):
            queue.enqueue(.markClientConfirmed(bookingId: bookingID))
        case .closed(let close):
            queue.enqueue(.closeBookingByOwner(close))
        case .restored(let bookingID):
            queue.enqueue(.restoreBookingByOwner(bookingId: bookingID))
        case .serviceChanged(let change):
            queue.enqueue(.updateBookingByOwner(change))
        }
    }

    /// The changes that count by phone (`markNoShow`), each followed by the visit's close where it has one.
    private func noShowChanged(_ change: LinkVisitChange) {
        switch change {
        case .noShow(let bookingID, let clientID, let markID, let markedAt, let forgiven):
            enqueue(bookingID: bookingID, clientID: clientID, thenClose: .noShow) { phone in
                var actions: [OutboundAction.Kind] = [
                    .markNoShow(bookingId: bookingID, phone: phone, markId: markID, markedAt: markedAt)
                ]
                if forgiven { actions.append(.forgiveNoShow(bookingId: bookingID, phone: phone, markId: markID)) }
                return actions
            }
        case .noShowForgiven(let bookingID, let clientID, let markID):
            enqueue(bookingID: bookingID, clientID: clientID) {
                [.forgiveNoShow(bookingId: bookingID, phone: $0, markId: markID)]
            }
        case .noShowUndone(let bookingID, let clientID, let markID):
            enqueue(bookingID: bookingID, clientID: clientID, thenClose: .reopened) {
                [.unmarkNoShow(bookingId: bookingID, phone: $0, markId: markID)]
            }
        case .noShowCorrected(let bookingID, let clientID, let markID):
            enqueue(bookingID: bookingID, clientID: clientID, thenClose: .completed) {
                [.unmarkNoShow(bookingId: bookingID, phone: $0, markId: markID)]
            }
        default:
            break
        }
    }

    /// Enqueues the no-show actions once the phone they count by is known (`phone(bookingID:clientID:)`), then the
    /// visit's close (`thenClose`, JOURNEY-04). The close goes even without a phone: the count is per phone, the
    /// visit's state is not. It goes after the mark, so a server that does not take closes yet (it answers TRY_AGAIN
    /// and the queue waits) still counts the no-show first.
    private func enqueue(
        bookingID: String, clientID: UUID, thenClose outcome: BookingClose.Outcome? = nil,
        _ actions: @escaping @MainActor (String) -> [OutboundAction.Kind]
    ) {
        Task {
            if let phone = await phone(bookingID: bookingID, clientID: clientID) {
                for action in actions(phone) { queue.enqueue(action) }
            }
            if let outcome { queue.enqueue(.closeBookingByOwner(BookingClose(bookingId: bookingID, outcome: outcome))) }
        }
    }

    /// The phone the server counts no-shows by: the booking's, else the one on her client record. Without one the
    /// count is not sent (it is per phone); the visit's close still is, and a "confirmed" from the server never reopens
    /// it.
    private func phone(bookingID: String, clientID: UUID) async -> String? {
        if let phone = snapshot.booking(id: bookingID)?.client.phone, !phone.isEmpty { return phone }
        let client = try? await vault.repository?.client(id: clientID)
        return client?.phoneE164.flatMap { $0.isEmpty ? nil : $0 }
    }

    // MARK: - Reads for the import

    /// Bookings whose server state a read that started at `tick` may not show yet: a change of hers still queued, or
    /// one whose answer came after the read started.
    func heldLocally(since tick: Int) -> Set<String> {
        Set(queue.pending.compactMap(\.kind.changedBookingID)).union(ledger.changed(after: tick))
    }

    /// The bookings of visits that still hold time but were not in the list (moved before the window, a page cut
    /// short): read one by one, a few per pass. A failed read waits for the next pass; it never stops the import.
    func lookUpMissing(linked: [Appointment], listed: [IncomingBooking], userID: String) async -> [IncomingBooking] {
        let listedIDs = Set(listed.map(\.id))
        let horizon = now().addingTimeInterval(-Self.lookBack)
        let missing = Set(linked.compactMap { visit -> String? in
            guard let id = visit.bookingID, visit.status.holdsTime, visit.endsAt > horizon,
                  !listedIDs.contains(id), !ledger.gone.contains(id) else { return nil }
            return id
        })
        var found: [IncomingBooking] = []
        for id in missing.sorted().prefix(Self.lookUpLimit) {
            do {
                if let booking = try await repository.booking(uid: userID, id: id) {
                    found.append(booking)
                } else {
                    ledger.noteGone(id)
                }
            } catch {
                continue
            }
        }
        return found
    }
}
