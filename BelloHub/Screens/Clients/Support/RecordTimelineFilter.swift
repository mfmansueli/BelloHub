//
//  RecordTimelineFilter.swift
//  BelloHub
//

import Foundation

/// The chips above the record's History (D128): everything, or one kind of line.
enum RecordTimelineFilter: String, CaseIterable, Identifiable, Sendable {
    case all
    /// Visits and what happened to bookings: pending records, cancellations, no-shows, reactions she noted.
    case visits
    /// Health forms, answers to her forms and the links still waiting for one.
    case answers
    case checkins

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .all: "clientRecord.timeline.filter.all"
        case .visits: "clientRecord.timeline.filter.visits"
        case .answers: "clientRecord.timeline.filter.answers"
        case .checkins: "clientRecord.timeline.filter.checkins"
        }
    }
}
