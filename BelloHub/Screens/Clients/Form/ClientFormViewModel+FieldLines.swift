//
//  ClientFormViewModel+FieldLines.swift
//  BelloHub
//

import Foundation

/// Decision 4 (D336): the new-client form asks her What to record lines about the client, next to the allergies,
/// with the same rows and answers About keeps (`ClientFieldRows`), so a line answered here reads there unchanged.
extension ClientFormViewModel {
    /// Her client lines switched on, for the professions she has, in her order.
    func fieldLines(template: RecordTemplate?, professions: [ProfessionID]) -> [ClientFieldRows.Row] {
        let blank = Client(name: "", createdAt: .distantPast, fieldEntries: draft.fieldEntries)
        return ClientFieldRows.rows(client: blank, template: template, professions: professions)
            .filter { $0.setting != nil }
    }

    /// What she wrote or chose for a line so far.
    func answer(for row: ClientFieldRows.Row) -> String {
        draft.fieldEntries.first { $0.key == row.key }?.value ?? ""
    }

    /// Writes a line's answer; an empty one takes it out.
    func setAnswer(_ value: String, for row: ClientFieldRows.Row) {
        let entry = ClientFieldRows.entry(for: row, value: value)
        draft.fieldEntries = ClientFieldRows.updating(draft.fieldEntries, with: entry)
    }
}
