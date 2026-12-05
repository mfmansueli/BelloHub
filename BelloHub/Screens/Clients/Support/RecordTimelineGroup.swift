//
//  RecordTimelineGroup.swift
//  BelloHub
//

import Foundation

/// A stretch of the record's History under one header: a month, or "To see" and "Before" when she came from the line
/// that says there is something to see. Her next booking is the first line of the first one (H3). Pure.
struct RecordTimelineGroup: Identifiable, Equatable, Sendable {
    enum Title: Hashable, Sendable {
        case month(Date)
        case toSee
        case before
        /// Lines with no day at all.
        case noDay
    }

    let title: Title
    var next: Appointment?
    var items: [RecordTimelineItem] = []

    var id: Title { title }

    /// `items` come filtered and in their order; `next` only when the filter shows bookings.
    static func make(
        items: [RecordTimelineItem], next: Appointment?, newFirst: Bool, calendar: Calendar
    ) -> [RecordTimelineGroup] {
        if newFirst, items.contains(where: \.isNew) {
            return [
                RecordTimelineGroup(title: .toSee, items: items.filter(\.isNew)),
                RecordTimelineGroup(title: .before, next: next, items: items.filter { !$0.isNew })
            ].filter { $0.next != nil || !$0.items.isEmpty }
        }
        var groups: [RecordTimelineGroup] = []
        if let next {
            groups.append(RecordTimelineGroup(title: .month(month(of: next.startsAt, calendar)), next: next))
        }
        for item in items {
            let title = item.date == .distantPast ? Title.noDay : .month(month(of: item.date, calendar))
            if groups.last?.title == title {
                groups[groups.count - 1].items.append(item)
            } else {
                groups.append(RecordTimelineGroup(title: title, items: [item]))
            }
        }
        return groups
    }

    /// Up to this many lines (headers, bookings and items), the History is built all at once; past it, lazily.
    static let eagerLineLimit = 40

    /// Whether the History is long enough to be built only as it scrolls into view. A short one is built at once: a
    /// lazy stack drops the rows that leave the screen, and Xcode's Dynamic Type audit, which enlarges the text in
    /// place, pushes the lower rows off the screen and then reports them as text that does not scale (lab run,
    /// 2026-12-05: the same rows passed in a plain stack). A long one stays lazy, so years of visits with photos
    /// never load all at once.
    static func isLong(_ groups: [RecordTimelineGroup]) -> Bool {
        let lines = groups.reduce(0) { $0 + 1 + ($1.next == nil ? 0 : 1) + $1.items.count }
        return lines > eagerLineLimit
    }

    private static func month(of date: Date, _ calendar: Calendar) -> Date {
        calendar.dateInterval(of: .month, for: date)?.start ?? date
    }
}
