//
//  ClientProfileViewModel+Forms.swift
//  BelloHub
//

import Foundation

/// The record's view of her forms' answers (FORMS-C, D133).
extension ClientProfileViewModel {
    /// The answers she has not reviewed yet (History marks them new).
    var newAnswerIDs: Set<UUID> {
        Set(formResponses.filter(\.isNew).map(\.id))
    }

    /// "What changed in your records": her own fields, first answer against the latest, and the fields she updated
    /// from a client's answer.
    var changes: [RecordChange] {
        RecordChanges.changes(visits: timeline.visits, extra: ClientFormAnswers.changes(formResponses))
    }
}
