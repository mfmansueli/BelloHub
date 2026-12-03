//
//  VisitServiceLine.swift
//  BelloHub
//

import Foundation

/// The line under the service on the visit form's top card (the approved prototype): when the visit happened and which
/// booking it is ("Today · booked for 16:00"; with its own time when it happened at another), or that a booking is
/// still to be chosen when several of today's fit. The words come in from the screen's language; pure, so the line is
/// tested without a screen.
enum VisitServiceLine {
    struct Words {
        /// "booked for %@", with the booking's time.
        let bookedFor: (String) -> String
        /// "Choose the booking".
        let chooseBooking: String
    }

    /// `time` is the visit's own, written unless the booking already says it.
    static func make(day: String, time: String, bookingTime: String?, asksBooking: Bool, words: Words) -> String {
        var parts = bookingTime == time ? [day] : ["\(day) · \(time)"]
        if let bookingTime {
            parts.append(words.bookedFor(bookingTime))
        } else if asksBooking {
            parts.append(words.chooseBooking)
        }
        return parts.joined(separator: " · ")
    }
}
