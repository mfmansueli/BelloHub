//
//  LastVisitDetails.swift
//  BelloHub
//

import Foundation

/// What she wrote on the client's last visit, in the order she reads it before repeating a treatment: technique,
/// products, result and reaction. Only written values: an empty field gives no row, and nothing is guessed from other
/// visits. The record already carries its corrections.
enum LastVisitDetails {
    struct Row: Hashable, Sendable {
        let label: String
        let value: String
    }

    static func rows(for record: TreatmentRecord, locale: Locale, list: ([String]) -> String) -> [Row] {
        var rows: [Row] = []
        func add(_ field: RecordCorrectableField, _ value: String?) {
            guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return }
            rows.append(Row(label: field.title.resolved(in: locale), value: value))
        }
        add(.technique, record.technique)
        add(.productsUsed, record.productsUsed.isEmpty ? nil : list(record.productsUsed))
        // "Neutral" is also what an older record holds when she chose no result, so it shows only next to her own
        // words; "not recorded" is no result at all.
        let detail = record.resultDetail?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let chosen = [.neutral, .notRecorded].contains(record.result) ? nil : record.result.title.resolved(in: locale)
        let result = [chosen, detail.isEmpty ? nil : detail].compactMap { $0 }.joined(separator: " · ")
        if !result.isEmpty {
            rows.append(Row(label: LocalizedStringResource("appointment.lastVisit.result").resolved(in: locale),
                            value: result))
        }
        add(.reaction, record.reaction)
        return rows
    }
}
