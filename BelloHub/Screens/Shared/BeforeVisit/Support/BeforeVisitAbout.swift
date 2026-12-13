//
//  BeforeVisitAbout.swift
//  BelloHub
//

import Foundation

/// What "Before you start" reads about the client before the paperwork (CV-AN2, CV-NT4): what is important to know
/// (the allergy first), the note she wrote for this visit, and the last time. "See all" opens the record's About, so
/// nothing about her is repeated in a sheet of its own (I22).
struct BeforeVisitAbout {
    let summary: BeforeVisitSummary
    /// The note for this visit (`Appointment.privateNote`, D318), shown on its day only.
    var note: String?
    /// The client wrote the note on her booking page (D319): it says so.
    var noteByClient = false
    let now: Date
    /// "See all": the record's About.
    var onOpenAbout: (() -> Void)?
    /// A last time with something written opens it; one with nothing written opens Register for it.
    var onOpenLast: ((BeforeVisitSummary.LastTime) -> Void)?

    /// The note, trimmed; nil when there is none.
    var visitNote: String? {
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }

    /// Nothing to read: no line about her, no note, no visit before.
    var isEmpty: Bool { summary.isEmpty && visitNote == nil }
}
