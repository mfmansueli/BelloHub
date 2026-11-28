//
//  DayOccupancy.swift
//  BelloHub
//

import Foundation

/// How full a day is, as the dots under each day of the week strip show it (up to three): measured against the room
/// she has that day, never the number of clients, so it reads the same with three clients a day or thirty. The share
/// is `WeekSummary.DayRow.fraction` (booked of booked plus what still fits), with the whole working day counted, also
/// today and the days before, so the dots never fill up as the hours go by. Pure.
enum DayOccupancy: Int, CaseIterable, Comparable, Sendable {
    /// Nothing booked: no dot.
    case empty
    /// Little booked: one dot.
    case low
    /// About half: two dots.
    case half
    /// Full or almost: three dots.
    case full

    /// The share of the day from which it shows two dots, and three.
    static let halfFrom = 0.4
    static let fullFrom = 0.8

    /// How many dots the day shows.
    var dots: Int { rawValue }

    static func < (lhs: DayOccupancy, rhs: DayOccupancy) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    /// The level of a day with `booked` visits of `capacity` (booked plus what still fits).
    static func level(booked: Int, capacity: Int) -> DayOccupancy {
        guard booked > 0 else { return .empty }
        // No room left at all: full, however few visits it took.
        guard capacity > booked else { return .full }
        let share = Double(booked) / Double(capacity)
        if share >= fullFrom { return .full }
        return share >= halfFrom ? .half : .low
    }

    /// Whether a day at this level has no room left (said "fully booked" rather than "almost full").
    static func hasNoRoom(booked: Int, capacity: Int) -> Bool {
        booked > 0 && capacity <= booked
    }

    /// One day of the strip: its level, and whether it has no room left at all.
    struct Reading: Equatable, Sendable {
        let level: DayOccupancy
        let noRoom: Bool
    }

    /// The reading of each day of the week containing `day` that she works or has visits on, from `WeekSummary`
    /// with the week's first instant as "now", so every day counts its whole working time. A day missing from the
    /// result has no hours and no visits.
    static func readings(weekOf day: Date, _ input: WeekSummary.Input, days: CalendarDays) -> [Date: Reading] {
        var whole = input
        whole.weekOf = day
        whole.now = days.week(containing: day).first ?? days.start(of: day)
        let summary = WeekSummary.make(whole, days: days)
        return Dictionary(summary.rows.map { row in
            (row.day, Reading(level: level(booked: row.booked, capacity: row.capacity),
                              noRoom: hasNoRoom(booked: row.booked, capacity: row.capacity)))
        }, uniquingKeysWith: { first, _ in first })
    }
}
