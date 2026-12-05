//
//  RecordChanges.swift
//  BelloHub
//

import Foundation

/// The changes the History shows as lines (D128, board 7G): for each field of her record template, the first finalized
/// visit that has an answer against the latest one, only when the two differ. Drafts are left out (not finished), and
/// so are visits with no answer for the field. The fields that changed most recently come first, at most
/// `limit`. Pure.
///
/// FORMS-C adds rows for her forms' results (her rule) and the fields a review updated; they are passed in `extra`
/// and placed before the visit fields, newest first.
enum RecordChanges {
    static let limit = 3

    static func changes(visits: [VisitSummary], extra: [RecordChange] = [], limit: Int = Self.limit) -> [RecordChange] {
        let finalized = visits.filter { $0.state != .draft }.sorted { $0.visitDate.date < $1.visitDate.date }
        var byKey: [String: [(visitID: UUID, moment: RecordChange.Moment)]] = [:]
        var order: [String] = []
        for visit in finalized {
            for entry in visit.record.fieldEntries ?? [] where !normalized(entry.value).isEmpty {
                if byKey[entry.key] == nil { order.append(entry.key) }
                byKey[entry.key, default: []].append((visit.id, .init(date: visit.visitDate.date, entry: entry)))
            }
        }
        let fields = order.compactMap { key -> RecordChange? in
            guard let moments = byKey[key], let first = moments.first, let last = moments.last,
                  moments.count > 1,
                  normalized(first.moment.entry.value) != normalized(last.moment.entry.value) else { return nil }
            return RecordChange(
                key: key, name: last.moment.entry.name, from: first.moment, to: last.moment, visitID: last.visitID
            )
        }
        .sorted { ($0.to.date, $0.key) > ($1.to.date, $1.key) }
        return Array((extra.sorted { $0.to.date > $1.to.date } + fields).prefix(limit))
    }

    /// The same answer typed with other spaces, capitals or order of options is the same answer.
    private static func normalized(_ value: String) -> String {
        TreatmentAnswerFormat.items(value)
            .map { $0.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil) }
            .sorted()
            .joined(separator: "\n")
    }
}
