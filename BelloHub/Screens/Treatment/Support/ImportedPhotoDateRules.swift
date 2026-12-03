//
//  ImportedPhotoDateRules.swift
//  BelloHub
//

import Foundation

/// The date of a photo she imports (D143r). It shows in the record and on a post, so it is the day the photo was taken,
/// as the picture says. One that does not say, or says a day to come, belongs to its visit: now while the visit is
/// today's, the visit's own day for an earlier one. Pure.
enum ImportedPhotoDateRules {
    /// `earlier` is how many photos the visit already has: the ones without a date stay in the order she added them.
    static func takenAt(written: Date?, visit: Date, earlier: Int, now: Date, calendar: Calendar) -> Date {
        if let written, written <= now { return written }
        if visit >= now || calendar.isDate(visit, inSameDayAs: now) { return now }
        return visit.addingTimeInterval(TimeInterval(earlier))
    }
}
