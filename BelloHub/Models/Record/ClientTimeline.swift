//
//  ClientTimeline.swift
//  BelloHub
//

import Foundation

/// A client's history as the record's "History" section shows it.
struct ClientTimeline: Equatable, Sendable {
    /// Newest first.
    let entries: [ClientTimelineEntry]
    /// The newest visit with a record (draft or finalized), shown on top as "Last visit".
    let lastVisit: VisitSummary?
    /// Photos tied to no record (or to one that no longer exists): kept, shown apart, and offered for organizing.
    let unlinkedPhotos: [Photo]

    static let empty = ClientTimeline(entries: [], lastVisit: nil, unlinkedPhotos: [])

    var visits: [VisitSummary] {
        entries.compactMap { entry -> VisitSummary? in
            guard case .visit(let visit) = entry else { return nil }
            return visit
        }
    }

    /// Every photo of the client, with a visit or without one.
    var photos: [Photo] { visits.flatMap(\.photos) + unlinkedPhotos }

    var pendingRecords: [Appointment] {
        entries.compactMap { entry -> Appointment? in
            guard case .pendingRecord(let appointment) = entry else { return nil }
            return appointment
        }
    }

    var drafts: [VisitSummary] { visits.filter { $0.state == .draft } }

    /// Every line but the last visit, which the record already shows on top.
    var linesAfterLastVisit: [ClientTimelineEntry] {
        guard let lastVisit else { return entries }
        let lastID = ClientTimelineEntry.visit(lastVisit).id
        return entries.filter { $0.id != lastID }
    }
}
