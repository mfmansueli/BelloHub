//
//  ClientHealthViewModel+Answer.swift
//  BelloHub
//

import Foundation

/// The parts of the one answer page that only the health form has (F16, CV-RE1, D306): what changed since the
/// client's earlier form, and the allergies she wrote, kept on the record from here ("Keep on record", CV-RE3).
extension ClientHealthViewModel {
    /// The client's form before the shown one, by date: what "Changed since last time" compares with.
    var previousForm: HealthForm? {
        guard let shown = shownForm, let signedAt = shown.signedAt else { return nil }
        return forms
            .filter { $0.id != shown.id && ($0.signedAt ?? .distantFuture) < signedAt }
            .max { ($0.signedAt ?? .distantPast) < ($1.signedAt ?? .distantPast) }
    }

    var changes: [HealthAnswerChange] {
        HealthAnswerChanges.changes(current: answerRows, previous: previousForm.map(rows(of:)))
    }

    /// The allergies she wrote on this form, by name.
    var answerAllergies: [String] {
        guard let form = shownForm else { return [] }
        return HealthAnswerChanges.allergyNames(
            in: form, question: catalog?.question(for: HealthAnswerChanges.allergiesKey)
        )
    }

    /// The ones the record does not have yet; "Keep on record" shows while there is one.
    var allergiesToKeep: [String] {
        HealthAnswerChanges.missing(answerAllergies, on: client?.allergies ?? [])
    }
}
