//
//  RequestedTimeCheck.swift
//  BelloHub
//

import Foundation

/// HOME-06: what her own calendar holds at the time a client asks to move to (2.11), so she sees it before she
/// answers. The server still checks the time on Accept; this only reads her iPhone. Pure.
enum RequestedTimeCheck: Equatable, Sendable {
    /// Nothing else in her calendar then.
    case free
    /// Another visit that holds time overlaps it.
    case otherVisit
    /// She blocked that time.
    case blocked

    /// The visit being moved (`request.bookingId`) never counts against its own new time.
    static func make(request: RescheduleRequest, visits: [Appointment], blocks: [TimeBlock]) -> RequestedTimeCheck {
        let asked = DateInterval(start: request.requestedStart, end: max(request.requestedEnd, request.requestedStart))
        let overlaps: (DateInterval) -> Bool = { $0.start < asked.end && asked.start < $0.end }
        if visits.contains(where: {
            $0.bookingID != request.bookingId && $0.status.holdsTime && overlaps($0.interval)
        }) {
            return .otherVisit
        }
        if blocks.contains(where: { overlaps($0.interval) }) { return .blocked }
        return .free
    }
}
