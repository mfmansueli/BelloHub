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
        /// "instead of %@", with the service she had chosen before the booking.
        let insteadOf: (String) -> String
    }

    /// Whether the row asks which service it was: no booking says it, none was chosen, and a visit saved without one
    /// keeps only the fallback word. It asks; saving without an answer stays allowed.
    static func asksService(
        hasBooking: Bool, chosen: String?, saved: String?, fallback: String, isLocked: Bool
    ) -> Bool {
        guard !isLocked, !hasBooking, chosen == nil else { return false }
        return [nil, "", fallback].contains(saved)
    }

    /// `time` is the visit's own, written unless the booking already says it. `replaced` is the service the booking
    /// took the place of, so the change is never silent.
    static func make(
        day: String, time: String, bookingTime: String?, replaced: String? = nil, asksBooking: Bool, words: Words
    ) -> String {
        var parts = bookingTime == time ? [day] : ["\(day) · \(time)"]
        if let bookingTime {
            parts.append(words.bookedFor(bookingTime))
            if let replaced { parts.append(words.insteadOf(replaced)) }
        } else if asksBooking {
            parts.append(words.chooseBooking)
        }
        return parts.joined(separator: " · ")
    }
}
