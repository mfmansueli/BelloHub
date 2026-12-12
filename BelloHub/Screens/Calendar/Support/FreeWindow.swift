//
//  FreeWindow.swift
//  BelloHub
//

import Foundation

/// A free stretch of a day where her shortest service still fits, with the start times she can book in it.
struct FreeWindow: Equatable, Identifiable, Sendable {
    let interval: DateInterval
    /// The bookable starts inside it, in time order (never empty).
    let starts: [Date]

    var id: Date { interval.start }

    /// The first start she can book in it.
    var firstStart: Date { starts.first ?? interval.start }

    /// The start a tap at `time` books: the latest one at or before it, or the first.
    func start(near time: Date) -> Date {
        starts.last { $0 <= time } ?? starts.first ?? interval.start
    }
}
