//
//  VisitFormExtras.swift
//  BelloHub
//

import Foundation

/// What the visit form holds only while it is open, beside the answers that are saved: what she said about a return,
/// what "Repeat the last one" brought, and how strong a reaction was. Pure.
struct VisitFormExtras: Equatable, Sendable {
    /// She chose "No return visit", which leaves no words in the record.
    var saidNoReturn = false
    /// The fields "Add to visit" filled: each says "from dictation" until she changes it (CV-DT9).
    var dictatedKeys: Set<String> = []
    /// The day of the return, when she picked one; the note holds it as she reads it.
    var returnDay: Date?
    /// The answers "Repeat" copied, by field key, the day they come from, and the form as it was before, for Undo.
    var repeated: [String: String] = [:]
    var repeatedFrom: Date?
    var beforeRepeat: TreatmentDraft?
    var carriedBeforeRepeat: TreatmentRecord?
    /// The reaction of this visit: with a severity it becomes the visit's incident when the visit is saved.
    var severity: IncidentSeverity?
    var followsUp = true
    /// The incident this form already wrote, so saving again changes it instead of adding another.
    var incidentID: UUID?

    /// The answer is still the one "Repeat" copied.
    func isRepeated(_ key: String, in draft: TreatmentDraft) -> Bool {
        guard let value = repeated[key] else { return false }
        return draft.value(for: key) == value
    }
}
