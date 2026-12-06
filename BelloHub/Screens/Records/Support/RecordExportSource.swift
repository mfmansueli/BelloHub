//
//  RecordExportSource.swift
//  BelloHub
//

import Foundation

/// Everything the vault holds about one client that an export may draw from, before `RecordExportSelector` cuts it
/// down by audience, switches and period.
struct RecordExportSource: Sendable {
    let client: Client
    let records: [TreatmentRecord]
    let corrections: [RecordCorrection]
    let incidents: [Incident]
    let photos: [Photo]
    let consents: [ConsentRecord]
    /// Every health form of hers, the ones she sent through her link and the ones filled in at a visit (D62-3).
    var healthForms: [HealthForm] = []
    var patchTests: [PatchTest] = []
    /// Her treatment plans, with the visits that count in them (D62-9).
    var plans: [SessionPlan] = []
    var appointments: [Appointment] = []
    /// The files she keeps for the client and the ones the client sent (D188 H2.5).
    var files: [ClientFile] = []
}
