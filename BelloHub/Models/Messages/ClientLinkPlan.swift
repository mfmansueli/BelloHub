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

    static func request(for appointment: Appointment, now: Date) -> Request {
        guard let bookingID = appointment.bookingID, !bookingID.isEmpty else { return .bookingPage(.addedByHand) }
        if appointment.status.holdsTime, appointment.endsAt > now { return .manageLink(bookingID: bookingID) }
        let tookPlace = appointment.status.holdsTime || appointment.status == .completed
        guard tookPlace, now < appointment.endsAt.addingTimeInterval(afterVisitInterval) else {
            return .bookingPage(.notActive)
        }
        return .manageLink(bookingID: bookingID)
    }

    /// The link a message carries: the check-in reply after the visit goes straight to the check-in page (WEB-03),
    /// every other message to the client's own page as it is.
    static func messageLink(_ choice: ClientLinkChoice, builtInKey: String?, endsAt: Date, now: Date) -> String? {
        guard let link = choice.link else { return nil }
        guard choice.source == .manageLink, endsAt <= now, builtInKey == BuiltInQuickReply.checkIn.rawValue else {
            return link
        }
        return link.hasSuffix("/") ? link + checkInPath : link + "/" + checkInPath
    }

    /// Whether a link fetched at `fetchedAt` can still go into a message now.
    static func canReuse(_ link: ClientManageLink, fetchedAt: Date, now: Date) -> Bool {
        now >= fetchedAt && now.timeIntervalSince(fetchedAt) < reuseInterval && link.expiresAt > now
    }
}
