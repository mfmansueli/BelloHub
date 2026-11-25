//
//  ClientLinkPlan.swift
//  BelloHub
//

import Foundation

/// Decides, before any call, whether a message about a visit can carry the client's own manage link: only a visit
/// that came from the booking page (it has the server's `bookingID`) and still holds its time, or took place less than
/// `afterVisitInterval` ago (WEB-03: the check-in, aftercare or "come back" message she sends afterwards opens the
/// client's own page; the server keeps the link for seven days after the visit). Cancelled and missed visits carry her
/// booking page. Pure: `now` is a parameter. `ClientLinkService` asks the server only when this says so.
enum ClientLinkPlan {
    enum Request: Equatable, Sendable {
        case manageLink(bookingID: String)
        case bookingPage(ClientLinkChoice.Reason)
    }

    /// A minted link is reused for this long (the server returns the same one for 30 minutes anyway).
    static let reuseInterval: TimeInterval = 25 * 60

    /// How long after a visit its link still goes into a message: six days, one less than the server keeps it, so a
    /// message never carries a link about to lapse.
    static let afterVisitInterval: TimeInterval = 6 * 24 * 3600

    /// The path the check-in page has under the client's own link (web `/m/<token>/checkin`).
    static let checkInPath = "checkin"

    /// The replies whose link, after the visit, opens the check-in page.
    private static let opensCheckIn: Set<String> = [
        BuiltInQuickReply.checkIn.rawValue, BuiltInQuickReply.aftercare.rawValue
    ]

    /// The path the health form has under the client's own link (web `/m/<token>/form`, D62-6).
    static let formPath = "form"

    static func request(for appointment: Appointment, now: Date) -> Request {
        guard let bookingID = appointment.bookingID, !bookingID.isEmpty else { return .bookingPage(.addedByHand) }
        return isLinkable(appointment, now: now) ? .manageLink(bookingID: bookingID) : .bookingPage(.notActive)
    }

    /// Whether a link to the client's own page still makes sense for the visit: it holds its time and has not ended, or
    /// it took place less than `afterVisitInterval` ago.
    static func isLinkable(_ appointment: Appointment, now: Date) -> Bool {
        if appointment.status.holdsTime, appointment.endsAt > now { return true }
        let tookPlace = appointment.status.holdsTime || appointment.status == .completed
        return tookPlace && now < appointment.endsAt.addingTimeInterval(afterVisitInterval)
    }

    /// D62-6 and the check-in after a visit: a visit she added by hand that the booking site does not know yet (her
    /// page was offline then, or it predates the registration) is registered when a message needs the client's own link
    /// (`registerManualBooking`), as long as that link still makes sense (`isLinkable`). Whether the client has a
    /// phone and her page is online is `ManualBookingRegistrationRule`, checked by the caller.
    static func registersOnDemand(_ appointment: Appointment, now: Date) -> Bool {
        appointment.origin == .manual && (appointment.bookingID ?? "").isEmpty && isLinkable(appointment, now: now)
    }

    /// The link a message carries: the check-in and aftercare replies after the visit go straight to the check-in page
    /// (WEB-03; the aftercare asks her to tell how she feels in one tap), every other message to the client's own page
    /// as it is.
    static func messageLink(_ choice: ClientLinkChoice, builtInKey: String?, endsAt: Date, now: Date) -> String? {
        guard let link = choice.link else { return nil }
        guard choice.source == .manageLink, endsAt <= now, Self.opensCheckIn.contains(builtInKey ?? "") else {
            return link
        }
        return link.hasSuffix("/") ? link + checkInPath : link + "/" + checkInPath
    }

    /// Whether the message's link opens the client's check-in page: the client's own link, after the visit.
    static func linksToCheckIn(_ choice: ClientLinkChoice, endsAt: Date, now: Date) -> Bool {
        choice.source == .manageLink && choice.link != nil && endsAt <= now
    }

    /// D62-6: the visit a "fill in your health form" link for one client travels with: her next visit from the
    /// booking site (it has the server's `bookingID`, so the sealed answer reaches the mailbox and is matched to her)
    /// that still holds its time, the soonest first; else her next visit added by hand, which is registered for it
    /// (`registersOnDemand`). `nil` when she has no visit to come.
    static func formVisit(among visits: [Appointment], now: Date) -> Appointment? {
        let upcoming = visits.filter { $0.status.holdsTime && $0.endsAt > now }
        let onSite = upcoming.filter { !($0.bookingID ?? "").isEmpty }
        let byHand = upcoming.filter { registersOnDemand($0, now: now) }
        return (onSite.isEmpty ? byHand : onSite).min { $0.startsAt < $1.startsAt }
    }

    /// The client's own link opened on the health form.
    static func formLink(_ link: String) -> String {
        link.hasSuffix("/") ? link + formPath : link + "/" + formPath
    }

    /// Whether a link fetched at `fetchedAt` can still go into a message now.
    static func canReuse(_ link: ClientManageLink, fetchedAt: Date, now: Date) -> Bool {
        now >= fetchedAt && now.timeIntervalSince(fetchedAt) < reuseInterval && link.expiresAt > now
    }
}
