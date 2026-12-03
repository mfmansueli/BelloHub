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

    var id: String { rawValue }
}
