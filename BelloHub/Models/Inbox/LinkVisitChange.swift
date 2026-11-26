//
//  LinkVisitChange.swift
//  BelloHub
//

import Foundation

/// A change she made in the app to a visit that came from her link. The server holds the booking (API.md section 8),
/// so each of these must reach it too (`cancelBookingByOwner`, `moveBookingByOwner`, `markNoShow`); otherwise the
/// client's manage page and the next sync still say "confirmed" (docs/agent-notes/fix-booking-status.md).
/// Closing a visit has no server call: the server keeps a past booking as confirmed and the importer never lets that
/// undo her close. Undoing a no-show removes its mark and confirms the booking again (`markNoShow` `unmark`);
/// undoing her cancel restores it (`restoreBookingByOwner`); a new service in Edit visit is `updateBookingByOwner`
/// (WORK-06/07).
enum LinkVisitChange: Equatable, Sendable {
    /// JOURNEY-02: `by` says who asked. A cancel she records for the client ("The client is cancelling") reaches the
    /// server as the client's, so the client is never told that the professional canceled.
    case cancelled(bookingID: String, by: CancelledBy)
    case moved(bookingID: String, startsAt: Date)
    /// `markID` is the visit's id, so a replay is the same mark (the server's marks are idempotent by id).
    case noShow(bookingID: String, clientID: UUID, markID: UUID, markedAt: Date, forgiven: Bool)
    case noShowForgiven(bookingID: String, clientID: UUID, markID: UUID)
    /// D62-8 "She confirmed": the client said yes to her, so the client's page shows it too.
    case clientConfirmed(bookingID: String)
    /// WORK-06: she undid her no-show right after marking it: the mark goes and the booking is confirmed again.
    case noShowUndone(bookingID: String, clientID: UUID, markID: UUID)
    /// WORK-06: she undid her cancel right after it.
    case restored(bookingID: String)
    /// WORK-07: she changed the service in Edit visit.
    case serviceChanged(BookingServiceChange)

    var bookingID: String {
        switch self {
        case .cancelled(let id, _), .moved(let id, _), .noShow(let id, _, _, _, _), .noShowForgiven(let id, _, _),
             .clientConfirmed(let id), .noShowUndone(let id, _, _), .restored(let id): id
        case .serviceChanged(let change): change.bookingId
        }
    }

    /// What the server must hear after a visit changed from `before` to `after`; nil for a visit made by hand or a
    /// change the server does not keep (a close, a note, a reminder).
    static func change(from before: Appointment, to after: Appointment) -> LinkVisitChange? {
        guard let bookingID = after.bookingID else { return nil }
        if after.status == .cancelled, before.status != .cancelled {
            return .cancelled(bookingID: bookingID, by: after.cancelledBy ?? .professional)
        }
        if after.status == .noShow, before.status != .noShow {
            return .noShow(
                bookingID: bookingID, clientID: after.clientID, markID: after.id, markedAt: after.updatedAt,
                forgiven: after.noShowForgiven
            )
        }
        if after.status == .noShow, after.noShowForgiven, !before.noShowForgiven {
            return .noShowForgiven(bookingID: bookingID, clientID: after.clientID, markID: after.id)
        }
        // She undid a no-show: the server's count forgets the mark and the booking is confirmed again.
        if before.status == .noShow, after.status.holdsTime {
            return .noShowUndone(bookingID: bookingID, clientID: after.clientID, markID: after.id)
        }
        if before.status == .cancelled, after.status.holdsTime { return .restored(bookingID: bookingID) }
        if after.status.holdsTime, after.startsAt != before.startsAt {
            return .moved(bookingID: bookingID, startsAt: after.startsAt)
        }
        if after.status.holdsTime, after.clientConfirmedAt != nil, before.clientConfirmedAt == nil {
            return .clientConfirmed(bookingID: bookingID)
        }
        if after.status.holdsTime, after.serviceName != before.serviceName || after.serviceID != before.serviceID
            || after.endsAt != before.endsAt || after.addOns != before.addOns
            || after.numberOfGuests != before.numberOfGuests, let change = BookingServiceChange(appointment: after) {
            return .serviceChanged(change)
        }
        return nil
    }
}
