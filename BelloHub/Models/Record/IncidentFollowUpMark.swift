//
//  IncidentFollowUpMark.swift
//  BelloHub
//

import Foundation

/// A reaction note that still asks for a follow-up, reduced to what the follow-up queue needs (JOURNEY-14): which
/// note, whose, and when it happened. Read from the note's clear part only, so no symptom, area or action leaves the
/// repository through it (like `RecordMark`).
struct IncidentFollowUpMark: Codable, Hashable, Sendable {
    let id: UUID
    let clientID: UUID
    let occurredAt: Date
    let needsFollowUp: Bool
}

extension IncidentFollowUpMark {
    init(_ incident: Incident) {
        self.init(
            id: incident.id, clientID: incident.clientID, occurredAt: incident.occurredAt,
            needsFollowUp: incident.needsFollowUp
        )
    }
}
