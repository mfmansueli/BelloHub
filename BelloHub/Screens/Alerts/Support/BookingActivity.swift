//
//  BookingActivity.swift
//  BelloHub
//

import Foundation

/// The "Booking activity" section of Alerts (HOME-INBOX-10): what her clients did through the link since she last
/// looked (a new booking, a cancellation, a move, a confirmation, running late), from `InboxSnapshot.unseenChanges`.
/// Her own changes are marked seen when the server takes them, so they never show here. Pure.
struct BookingActivity: Equatable, Sendable {
    enum Kind: String, Equatable, Sendable {
        case booked
        case cancelled
        case moved
        case confirmed
        case late
    }

    /// HOME-07: the step a change asks of her, beside Open.
    enum FollowUp: Equatable, Sendable {
        /// "Is running late": answer the client about the visit.
        case reply(visitID: UUID)
        /// A client canceled and somebody waits for a time: the waitlist (2.9), where the freed time is offered.
        case offerTime
        /// A client canceled and nobody waits: a message about the visit, to book again.
        case message(visitID: UUID)
        /// JOURNEY-07: a booking at her no-show limit: her client's no-show history, where the count starts again.
        case noShowLimit(clientID: UUID)
    }

    struct Item: Identifiable, Equatable, Sendable {
        /// The booking's id.
        let id: String
        let kind: Kind
        let clientName: String
        let startsAt: Date
        /// Her calendar visit for this booking, when the sync mirrored it.
        let visitID: UUID?
        /// Where a move started from, when this iPhone read the booking before it (JOURNEY-19).
        var movedFrom: Date?
        /// JOURNEY-07: a new booking made while the client was at her no-show limit ("Just tell me").
        var atNoShowLimit = false
        /// Her client with the booking's phone, for Message and Start the count again.
        var clientID: UUID?
    }

    /// Older changes are not news any more.
    static let window: TimeInterval = 7 * 86_400
    static let limit = 8

    let items: [Item]
    /// How many changes there are beyond `items`.
    let moreCount: Int

    var isEmpty: Bool { items.isEmpty }
    var count: Int { items.count + moreCount }

    static let empty = BookingActivity(items: [], moreCount: 0)

    static func make(
        changes: [IncomingBooking], visitIDs: [String: UUID], movedFrom: [String: Date] = [:],
        clientIDs: [String: UUID] = [:], now: Date
    ) -> BookingActivity {
        let recent = changes.filter { $0.updatedAt >= now.addingTimeInterval(-window) }.compactMap { booking -> Item? in
            guard let kind = kind(of: booking) else { return nil }
            return Item(
                id: booking.id, kind: kind, clientName: booking.client.name, startsAt: booking.startsAt,
                visitID: visitIDs[booking.id], movedFrom: kind == .moved ? movedFrom[booking.id] : nil,
                atNoShowLimit: kind == .booked && booking.noShowLimitReached, clientID: clientIDs[booking.client.phone]
            )
        }
        return BookingActivity(items: Array(recent.prefix(limit)), moreCount: max(recent.count - limit, 0))
    }

    /// The follow-up of a change: Reply for "running late", the waitlist or a message for a cancellation, the no-show
    /// history for a booking at her limit. Nothing for any other new booking, a move or a confirmation, which only
    /// need to be seen.
    static func followUp(for item: Item, hasWaitlist: Bool) -> FollowUp? {
        if item.atNoShowLimit, let clientID = item.clientID { return .noShowLimit(clientID: clientID) }
        switch item.kind {
        case .late: return item.visitID.map { FollowUp.reply(visitID: $0) }
        case .cancelled:
            if hasWaitlist { return .offerTime }
            return item.visitID.map { FollowUp.message(visitID: $0) }
        case .booked, .moved, .confirmed: return nil
        }
    }

    /// How close the confirmation must be to the booking's last change to be that change: the server stamps both in one
    /// write, so they differ by at most the write's own time.
    static let sameChange: TimeInterval = 5

    /// A moved booking the client then confirmed (JOURNEY-19): the confirmation is the last thing that happened when
    /// it is the booking's last change. The server keeps no time of the move, so a confirmation older than the last
    /// change means the move came after it.
    static func confirmedLast(_ booking: IncomingBooking) -> Bool {
        guard let confirmed = booking.clientConfirmedAt else { return false }
        return confirmed >= booking.updatedAt.addingTimeInterval(-sameChange)
    }

    /// What the client did, by what the booking says now; nil for what is not hers to tell (her own cancel, a
    /// completed visit, a request, which has its own section).
    static func kind(of booking: IncomingBooking) -> Kind? {
        switch booking.status {
        case .cancelledByClient:
            return .cancelled
        case .confirmed:
            if booking.lateByMinutes != nil { return .late }
            if booking.rescheduleCount > 0 { return confirmedLast(booking) ? .confirmed : .moved }
            if booking.clientConfirmedAt != nil { return .confirmed }
            return booking.origin == "manual" ? nil : .booked
        case .pendingApproval, .cancelledByPro, .declined, .completed, .noShow:
            return nil
        }
    }
}
