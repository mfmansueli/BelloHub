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

    private static func month(of date: Date, _ calendar: Calendar) -> Date {
        calendar.dateInterval(of: .month, for: date)?.start ?? date
    }
}
