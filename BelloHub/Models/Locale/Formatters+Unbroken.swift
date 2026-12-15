//
//  Formatters+Unbroken.swift
//  BelloHub
//

import Foundation

extension Formatters {
    /// `text` as a line shows it: a stretch of time never breaks inside ("9:30–" over "10:30 AM", FD-74), so a long
    /// line wraps before or after the whole range. Word joiners hold the dash to the times beside it and the thin
    /// spaces some languages put around it ("09:30 – 10:30" in Portuguese and French) become the narrow no-break
    /// space of the same width. Nothing to see and nothing to hear: `SpokenLabel` drops the joiners, so a line shown
    /// through `Text(spoken:)` reads as before. One owner for every line that shows a range (the Calendar's day line,
    /// Booked, the iPhone Calendar's live line).
    static func unbroken(_ text: String) -> String {
        text.replacingOccurrences(of: "\u{2009}", with: "\u{202F}")
            .replacingOccurrences(of: "\u{2013}", with: "\u{2060}\u{2013}\u{2060}")
    }
}
