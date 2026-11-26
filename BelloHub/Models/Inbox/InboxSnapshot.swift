//
//  InboxSnapshot.swift
//  BelloHub
//

import Foundation

/// What `BookingSyncService` last learned from the server, kept per user so the inbox opens with the last known state
/// before the network answers. Operational data the server already holds (no clinical content); it is removed on
/// sign-out.
struct InboxSnapshot: Equatable, Codable, Sendable {
    var bookings: [IncomingBooking] = []
    var rescheduleRequests: [RescheduleRequest] = []
    var waitlist: [WaitlistRequest] = []
    var syncedAt: Date?
    /// Booking ids whose last server change she has seen in the inbox (new bookings, cancellations and client
    /// confirmations are shown until then).
    var seenUpdates: [String: Date] = [:]
    /// HOME-05: the waitlist offers and suggested times the server holds, with their one-time keys, until they expire.
    var offers: [HeldOffer] = []
    /// JOURNEY-19: the start a client's booking had before she last saw it move, by booking id, so the activity card
    /// says "from → to". The server keeps no old start; this iPhone remembers the one it last read.
    var movedFrom: [String: Date] = [:]
    /// JOURNEY-07: clients she paused who tried to book, as the server keeps them.
    var attempts: [BookingAttempt] = []
    /// D82: bookings from an unproven phone she answered "Is this {client}?" for (yes, or somebody else).
    var identityAnswered: Set<String> = []

    var pendingRequests: [IncomingBooking] {
        bookings.filter(\.isPendingRequest).sorted { $0.createdAt < $1.createdAt }
    }

    /// Waiting for her answer, and still about the visit as it is (JOURNEY-16).
    var pendingReschedules: [RescheduleRequest] {
        rescheduleRequests
            .filter { $0.isPending && !$0.isOutlived(by: booking(id: $0.bookingId)) }
            .sorted { $0.createdAt < $1.createdAt }
    }

    var waiting: [WaitlistRequest] {
        waitlist.filter(\.isWaiting).sorted { $0.createdAt < $1.createdAt }
    }

    /// Confirmed, cancelled or client-confirmed bookings she has not looked at since they changed, newest first.
    var unseenChanges: [IncomingBooking] {
        bookings
            .filter {
                !$0.isPendingRequest && $0.status != .declined && (seenUpdates[$0.id] ?? .distantPast) < $0.updatedAt
            }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    /// Tries she has not looked at since their last one, newest first. Seen is kept by try, so a new one shows again.
    var unseenAttempts: [BookingAttempt] {
        attempts.filter { (seenUpdates[Self.attemptSeenKey($0.id)] ?? .distantPast) < $0.lastAt }
            .sorted { $0.lastAt > $1.lastAt }
    }

    /// Where a try's "seen" lives in `seenUpdates`, apart from the booking ids.
    static func attemptSeenKey(_ id: String) -> String { "attempt." + id }

    func booking(id: String) -> IncomingBooking? { bookings.first { $0.id == id } }
    func rescheduleRequest(id: String) -> RescheduleRequest? { rescheduleRequests.first { $0.id == id } }

    // MARK: - Offers in flight (HOME-05)

    /// The newest hold for this person or request whose link still books the time.
    func liveOffer(_ kind: HeldOffer.Kind, targetID: String, now: Date) -> HeldOffer? {
        offers.last { $0.kind == kind && $0.targetID == targetID && $0.isLive(now: now) }
    }

    /// Suggested times still held whose request is declined, oldest first (Alerts lists them until they expire).
    func liveSuggestions(now: Date) -> [HeldOffer] {
        offers.filter { offer in
            offer.kind == .suggestion && offer.isLive(now: now) && booking(id: offer.targetID)?.status == .declined
        }
        .sorted { $0.expiresAt < $1.expiresAt }
    }

    /// Keeps `offer` as the one hold of its person, and drops what expired.
    mutating func keep(_ offer: HeldOffer, now: Date) {
        offers.removeAll { !$0.isLive(now: now) || ($0.kind == offer.kind && $0.targetID == offer.targetID) }
        offers.append(offer)
    }

    /// Takes a new read of the bookings, remembering where each one that moved started before (JOURNEY-19). While a
    /// move is unseen the first start stays, so two moves in a row read from the time she knew; bookings gone from the
    /// read are forgotten.
    mutating func replaceBookings(with fetched: [IncomingBooking]) {
        var moves = movedFrom.filter { id, _ in fetched.contains { $0.id == id } }
        for booking in fetched {
            guard let old = self.booking(id: booking.id), old.startsAt != booking.startsAt else { continue }
            let unseen = (seenUpdates[booking.id] ?? .distantPast) < old.updatedAt
            if moves[booking.id] == nil || !unseen { moves[booking.id] = old.startsAt }
        }
        movedFrom = moves
        bookings = fetched
    }

    mutating func dropExpiredOffers(now: Date) {
        offers.removeAll { !$0.isLive(now: now) }
    }
}

extension InboxSnapshot {
    /// Written by hand so a cache from before a field existed (`offers`, HOME-05) still opens instead of being thrown
    /// away; in an extension, so the memberwise initializer stays.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            bookings: try container.decodeIfPresent([IncomingBooking].self, forKey: .bookings) ?? [],
            rescheduleRequests: try container.decodeIfPresent([RescheduleRequest].self, forKey: .rescheduleRequests)
                ?? [],
            waitlist: try container.decodeIfPresent([WaitlistRequest].self, forKey: .waitlist) ?? [],
            syncedAt: try container.decodeIfPresent(Date.self, forKey: .syncedAt),
            seenUpdates: try container.decodeIfPresent([String: Date].self, forKey: .seenUpdates) ?? [:],
            offers: try container.decodeIfPresent([HeldOffer].self, forKey: .offers) ?? [],
            movedFrom: try container.decodeIfPresent([String: Date].self, forKey: .movedFrom) ?? [:],
            attempts: try container.decodeIfPresent([BookingAttempt].self, forKey: .attempts) ?? [],
            identityAnswered: try container.decodeIfPresent(Set<String>.self, forKey: .identityAnswered) ?? []
        )
    }
}
