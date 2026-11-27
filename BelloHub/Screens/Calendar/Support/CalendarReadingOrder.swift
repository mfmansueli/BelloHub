//
//  CalendarReadingOrder.swift
//  BelloHub
//

import Foundation

/// The order VoiceOver reads the calendar in (accessibility-excellence.md section 3, item 2). The day timeline draws
/// its hour rows, bands and visits in layers, and SwiftUI reads layers one after the other: every hour first, then
/// every visit. These priorities put them back in time order (`accessibilitySortPriority`: higher reads first), and
/// on the week grid each day's heading is followed by that day's column, so the grid reads day by day instead of
/// seven headings and then a mix of columns. Pure.
enum CalendarReadingOrder {
    /// What starts at a minute of the timeline. At the same minute a visit reads first, then a break or block, then
    /// the hour row that would add a visit there.
    enum Layer: Int, Sendable {
        case hour = 0
        case band = 1
        case visit = 2
    }

    /// The priority of something that starts at `start` on a timeline that starts at `windowStart`.
    static func priority(of start: Date, from windowStart: Date, layer: Layer) -> Double {
        let minutes = (start.timeIntervalSince(windowStart) / 60).rounded(.down)
        return -(minutes * 3) + Double(layer.rawValue)
    }

    /// The week grid: day `index` (0 is the first column) reads its heading, then its column, before the next day.
    static func weekPriority(day index: Int, isHeading: Bool) -> Double {
        -Double(index * 2) - (isHeading ? 0 : 1)
    }
}
