//
//  ServiceEditorPart.swift
//  BelloHub
//

import Foundation

/// What most services do not use, so the form draws it only once it exists and offers it under "Add to service" until
/// then (design language "Only what exists", canvas E10, E11).
enum ServiceEditorPart: String, CaseIterable, Identifiable, Sendable {
    /// Areas, lengths or sizes, each with its own time and price (D183).
    case options
    /// Prep, processing and clean-up in her calendar (D56).
    case extraTime

    var id: Self { self }
}
