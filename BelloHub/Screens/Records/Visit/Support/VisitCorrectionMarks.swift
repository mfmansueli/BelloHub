//
//  VisitCorrectionMarks.swift
//  BelloHub
//

import Foundation

/// Which fields of a visit were corrected after the lock, and when (the prototype's "Corrected 2 days ago · Typed it
/// wrong" under the field): the latest correction of each field, counted in whole calendar days back from `now`, with
/// the reason she gave. A correction without a reason (a visit-day change) has no line: the line is there to say why.
enum VisitCorrectionMarks {
    struct Mark: Equatable, Sendable {
        let daysAgo: Int
        let reason: String
    }

    static func mark(
        fieldKey: String, in corrections: [RecordCorrection], now: Date, calendar: Calendar
    ) -> Mark? {
        guard let latest = corrections.filter({ $0.fieldKey == fieldKey }).max(by: { $0.createdAt < $1.createdAt })
        else { return nil }
        let reason = latest.reason?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !reason.isEmpty else { return nil }
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: latest.createdAt), to: calendar.startOfDay(for: now)
        ).day ?? 0
        return Mark(daysAgo: max(days, 0), reason: reason)
    }
}
