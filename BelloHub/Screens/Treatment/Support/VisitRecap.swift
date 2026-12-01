//
//  VisitRecap.swift
//  BelloHub
//

import Foundation

/// "Summary" on the Saved step (the approved prototype): how it went, then every field she filled in the form's
/// order, then how many photos. Only what she wrote; an empty field is left out. The screen gives the words and turns
/// an answer into text (yes or no in her language). Pure.
enum VisitRecap {
    struct Row: Identifiable, Equatable, Sendable {
        let id: String
        let label: String
        let value: String
    }

    struct Words {
        let howItWent: String
        let photos: String
        let result: (RecordResult) -> String
        let answer: (String, TreatmentFormField) -> String
        let count: (Int) -> String
    }

    static func rows(draft: TreatmentDraft, fields: [TreatmentFormField], photoCount: Int, words: Words) -> [Row] {
        var rows: [Row] = []
        if let result = draft.result, result != .notRecorded {
            rows.append(Row(id: "result", label: words.howItWent, value: words.result(result)))
        }
        for field in fields {
            let value = draft.value(for: field.key)
            guard !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
            rows.append(Row(id: field.key, label: field.name, value: words.answer(value, field)))
        }
        if photoCount > 0 { rows.append(Row(id: "photos", label: words.photos, value: words.count(photoCount))) }
        return rows
    }
}
