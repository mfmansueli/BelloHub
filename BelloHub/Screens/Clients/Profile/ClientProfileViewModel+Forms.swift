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

    /// The day each of her fields was kept from an answer, while it still says it ("Since 3 Dec, from an answer").
    var fieldSources: [String: Date] {
        FormRememberedSource.dates(of: snapshot?.client.fieldEntries ?? [], responses: formResponses)
    }

    /// The changes History shows: her own fields, first answer against the latest, and the fields she updated from a
    /// client's answer.
    var changes: [RecordChange] {
        RecordChanges.changes(visits: timeline.visits, extra: ClientFormAnswers.changes(formResponses))
    }

    /// A change's line opens About on the same record, with its field marked.
    func showAbout(fieldKey: String) {
        highlightedField = fieldKey
        section = .info
    }
}
