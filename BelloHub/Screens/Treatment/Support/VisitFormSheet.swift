//
//  VisitFormSheet.swift
//  BelloHub
//

import Foundation

/// What opens over the visit form, one at a time.
enum VisitFormSheet: String, Identifiable {
    case service
    case plan
    case reuse
    case about
    /// O9 (D299): What to record, at the visit's tab, without leaving the visit.
    case whatToRecord

    var id: String { rawValue }
}
