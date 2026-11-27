//
//  IncidentPrefill.swift
//  BelloHub
//

import Foundation

/// A reaction note started from a client's check-in (CLI-01, FT-10): dated when the client sent it, with the client's
/// own words in the notes for her to keep, edit or clear. Symptoms and severity stay hers to choose: nothing is
/// inferred from what the client wrote.
struct IncidentPrefill: Hashable, Sendable {
    let occurredAt: Date
    let notes: String
}
