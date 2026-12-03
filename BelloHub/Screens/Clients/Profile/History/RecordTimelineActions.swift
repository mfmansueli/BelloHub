//
//  RecordTimelineActions.swift
//  BelloHub
//

import Foundation

/// Where each History line leads (D128). The record screen builds it; FORMS-B and FORMS-C fill `openLink` and
/// `openAnswer` (nil: the line is read-only until they land).
struct RecordTimelineActions {
    var openVisit: (VisitSummary) -> Void = { _ in }
    /// A visit by its record id (a kept check-in about a visit, a field that changed between visits).
    var openRecord: (UUID) -> Void = { _ in }
    var fillPending: (Appointment) -> Void = { _ in }
    var openIncident: (Incident) -> Void = { _ in }
    /// A check-in still in Alerts: its card there, where she keeps or deletes it.
    var openMailboxItem: (String) -> Void = { _ in }
    var openHealthForm: (UUID) -> Void = { _ in }
    var openAnswer: ((UUID) -> Void)?
    var openLink: ((String) -> Void)?
    /// The About tab of the same record, with the field that changed marked.
    var openAbout: (_ fieldKey: String) -> Void = { _ in }
    var organizePhotos: () -> Void = {}
}
