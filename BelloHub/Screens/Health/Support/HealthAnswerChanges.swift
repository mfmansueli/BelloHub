//
//  HealthAnswerChanges.swift
//  BelloHub
//

import Foundation

/// "Changed since last time" on the answer page (F16, CV-RE1, D306): the answers of this health form that differ from
/// the client's earlier one, in this form's order. An answer left blank now is not a change (the client skipped it);
/// with no earlier form nothing has changed. Also the allergies she wrote, by name, for "Keep on record". Pure.
enum HealthAnswerChanges {
    static let allergiesKey = "allergies"

    static func changes(
        current: [HealthAnswerSummary.Row], previous: [HealthAnswerSummary.Row]?
    ) -> [HealthAnswerChange] {
        guard let previous else { return [] }
        let earlier = Dictionary(previous.map { ($0.key, $0) }, uniquingKeysWith: { first, _ in first })
        return current.compactMap { row in
            guard row.isAnswered else { return nil }
            let before = earlier[row.key].flatMap { $0.isAnswered ? $0.value : nil }
            guard before != row.value else { return nil }
            return HealthAnswerChange(key: row.key, name: row.name, before: before, after: row.value)
        }
    }

    /// The allergies ticked on the form, by the names the question gives them ("None" is not an allergy).
    static func allergyNames(in form: HealthForm, question: HealthQuestion?) -> [String] {
        guard case .choices(let keys)? = form.answers[allergiesKey] else { return [] }
        return keys.filter { $0 != HealthOption.noneKey }.map { question?.optionName(for: $0) ?? $0 }
    }

    /// What "Keep on record" adds: the form's allergies the record does not have yet, compared without case.
    static func missing(_ names: [String], on record: [String]) -> [String] {
        let known = Set(record.map { $0.lowercased() })
        return names.filter { !known.contains($0.lowercased()) }
    }
}
