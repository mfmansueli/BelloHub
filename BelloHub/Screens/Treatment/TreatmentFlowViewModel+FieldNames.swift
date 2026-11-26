//
//  TreatmentFlowViewModel+FieldNames.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    /// The names of the fields the flow adds itself, in her language.
    struct FieldNames: Equatable, Sendable {
        var serviceFallback: String
        var notes: String
        var recommendation: String
        var aftercare = "Aftercare"
        var reaction = "Reaction"
        var reminder = "Remember next time"
    }
}
