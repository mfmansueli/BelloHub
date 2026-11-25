//
//  IncidentDraft.swift
//  BelloHub
//

import Foundation

/// What she has chosen and typed on the incident sheet. Nothing about what happened is chosen for her (CLI-05,
/// WORK-03): a quick save must never record a symptom, severity, area or action that may not be true.
struct IncidentDraft: Equatable {
    var recordID: UUID?
    var symptoms: Set<IncidentSymptom> = []
    var severity: IncidentSeverity?
    var area: IncidentArea?
    var actions: Set<IncidentAction> = []
    var notes = ""
    var followUp = true
}
