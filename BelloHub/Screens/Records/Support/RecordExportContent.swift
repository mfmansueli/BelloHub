//
//  RecordExportContent.swift
//  BelloHub
//

import Foundation

/// Exactly what goes into one exported PDF, already cut down by `RecordExportSelector`: nothing in it is private unless
/// the options let it be. The builder and the exporter only draw it.
struct RecordExportContent: Equatable, Sendable {
    struct Health: Equatable, Sendable {
        var allergies: [String]
        var sensitivities: [String]
        /// Her own important note about the client: only in a health professional's copy.
        var importantNote: String?
        /// The dated lines she remembers always, under the same rule as the note.
        var rememberedLines: [RememberedLine] = []
        /// Her own fields about the client, under the same rule as the note.
        var fields: [RecordFieldEntry] = []

        var isEmpty: Bool {
            allergies.isEmpty && sensitivities.isEmpty && importantNote == nil && rememberedLines.isEmpty
                && fields.isEmpty
        }
    }

    /// What she likes and asks for every time (4.4), part of everything about her (D62-3).
    struct Knowledge: Equatable, Sendable {
        var preferences: [String]
        var recurringRequests: [String]

        var isEmpty: Bool { preferences.isEmpty && recurringRequests.isEmpty }
    }

    /// A treatment plan and where the client is in it. Her notes are nil here unless the options included them.
    struct Plan: Equatable, Sendable {
        var plan: SessionPlan
        let progress: SessionPlanProgress
    }

    struct Treatment: Equatable, Sendable {
        /// Internal notes are nil here unless the options included them.
        var record: TreatmentRecord
        var corrections: [RecordCorrection]
    }

    let options: ExportOptions
    let clientName: String
    let health: Health?
    /// Kind and date; the photo of a signed paper never leaves the vault in an export (D55). A consent signed by link
    /// keeps who signed, the drawn signature and the selfie (D188, D191): they are the client's own proof.
    let consents: [ConsentRecord]
    let treatments: [Treatment]
    let incidents: [Incident]
    let photos: [Photo]
    /// Nil when there is nothing to say.
    var knowledge: Knowledge?
    /// Her health forms, newest first: with the health history.
    var healthForms: [HealthForm] = []
    /// Her patch-test log, newest first: with the health history.
    var patchTests: [PatchTest] = []
    /// Her treatment plans, the most recently started first: with the treatments.
    var plans: [Plan] = []
    /// The client's files (D188 H2.5), newest first: with the consents (her documents).
    var files: [ClientFile] = []
}
