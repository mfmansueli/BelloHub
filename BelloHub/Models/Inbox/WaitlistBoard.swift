//
//  WaitlistBoard.swift
//  BelloHub
//

import Foundation

/// What the waitlist (2.9) shows, worked out from the inbox snapshot: every time that opened up (a future visit a
/// client or she cancelled that nobody has taken since), the people who can come on one of those days, each matched to
/// the earliest open time their days cover, and everybody else still waiting. An offer carries the person's own
/// service when they named one (HOME-08); the server checks it fits. Pure, so the Alerts tab, Home and the waitlist
/// screen read the same answer; it takes `now`.
struct WaitlistBoard: Equatable, Sendable {
    /// A cancelled visit whose time is free again.
    struct OpenTime: Hashable, Sendable {
        let bookingID: String
        let serviceID: String
        let serviceName: String
        let clientName: String
        let startsAt: Date
        let endsAt: Date

        var minutes: Int { max(Int(endsAt.timeIntervalSince(startsAt) / 60), 0) }
    }

    /// Every open time, earliest first.
    let openTimes: [OpenTime]
    /// Waiting (or already offered) with an open time in their days, oldest request first.
    let forThatDay: [WaitlistRequest]
    /// Everybody else still waiting, oldest first.
    let others: [WaitlistRequest]
    /// The open time each person of `forThatDay` is offered: the earliest their days cover.
    let matches: [String: OpenTime]

    init(
        openTimes: [OpenTime], forThatDay: [WaitlistRequest], others: [WaitlistRequest],
        matches: [String: OpenTime] = [:]
    ) {
        self.openTimes = openTimes
        self.forThatDay = forThatDay
        self.others = others
        self.matches = matches
    }

    /// The earliest open time (the hero of 2.9).
    var openTime: OpenTime? { openTimes.first }

    var isEmpty: Bool { forThatDay.isEmpty && others.isEmpty }

    /// The people "Offer to everyone" reaches: with an open time in their days and not offered yet.
    var offerable: [WaitlistRequest] { forThatDay.filter(\.isWaiting) }

    /// What an offer to `entry` at `open` carries: the person's own service when they named one, else the cancelled
    /// visit's.
    static func service(for entry: WaitlistRequest, at open: OpenTime) -> (id: String, name: String) {
        guard let id = entry.serviceId, !id.isEmpty else { return (open.serviceID, open.serviceName) }
        return (id, entry.serviceName ?? open.serviceName)
    }

    /// `freed`: a time she has just freed herself (Cancel's done screen, WORK-09), put before every other open time so
    /// the people it fits are matched to it; ignored once it has started.
    static func make(
        snapshot: InboxSnapshot, timeZone: TimeZone, now: Date, freed: OpenTime? = nil
    ) -> WaitlistBoard {
        let found = openTimes(in: snapshot.bookings, now: now)
        let open = freed.flatMap { $0.startsAt > now ? $0 : nil }
            .map { freed in [freed] + found.filter { $0.bookingID != freed.bookingID } } ?? found
        let listed = snapshot.waitlist
            .filter { $0.status != .booked }
            .sorted { $0.createdAt < $1.createdAt }
        var matches: [String: OpenTime] = [:]
        for entry in listed {
            matches[entry.id] = open.first { entry.covers(day: dayKey($0.startsAt, timeZone: timeZone)) }
        }
        return WaitlistBoard(
            openTimes: open,
            forThatDay: listed.filter { matches[$0.id] != nil },
            others: listed.filter { matches[$0.id] == nil && $0.isWaiting },
            matches: matches
        )
    }

    /// The earliest future cancellation whose time no confirmed booking has taken since.
    static func openTime(in bookings: [IncomingBooking], now: Date) -> OpenTime? {
        openTimes(in: bookings, now: now).first
    }

    /// Every future cancellation whose time no confirmed booking has taken since, earliest first.
    static func openTimes(in bookings: [IncomingBooking], now: Date) -> [OpenTime] {
        let taken = bookings.filter { $0.status.holdsTime }
        return bookings
            .filter { [.cancelledByClient, .cancelledByPro].contains($0.status) && $0.startsAt > now }
            .filter { cancelled in
                !taken.contains { $0.startsAt < cancelled.endsAt && cancelled.startsAt < $0.endsAt }
            }
            .sorted { $0.startsAt < $1.startsAt }
            .map {
                OpenTime(
                    bookingID: $0.id, serviceID: $0.serviceId, serviceName: $0.serviceName, clientName: $0.client.name,
                    startsAt: $0.startsAt, endsAt: $0.endsAt
                )
            }
    }

    /// The time a visit she cancelled frees, as the server knows its service (ids are lower-case uuids); nil for a
    /// visit with no service, which the waitlist cannot offer.
    static func freedTime(by visit: Appointment, clientName: String) -> OpenTime? {
        guard let serviceID = visit.serviceID else { return nil }
        return OpenTime(
            bookingID: visit.bookingID ?? visit.id.uuidString.lowercased(),
            serviceID: serviceID.uuidString.lowercased(), serviceName: visit.serviceName, clientName: clientName,
            startsAt: visit.startsAt, endsAt: visit.endsAt
        )
    }

    /// `yyyy-MM-dd` in the business time zone: the form the server writes `dayFrom` / `dayTo` in.
    static func dayKey(_ date: Date, timeZone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}
