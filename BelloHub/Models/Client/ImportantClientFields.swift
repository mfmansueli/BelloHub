//
//  ImportantClientFields.swift
//  BelloHub
//

import Foundation

/// "Important to know" from her own client fields: the marked ones that have an answer, as label and answer, in her
/// order. One owner, so the record, the appointment, Home and the visit form say the same.
enum ImportantClientFields {
    static func entries(
        client: Client, template: RecordTemplate?, professions: [ProfessionID]
    ) -> [(label: String, entry: RecordFieldEntry)] {
        let answered = (client.fieldEntries ?? []).filter { !isBlank($0.value) }
        return (template?.importantClientFields(for: professions) ?? []).compactMap { setting in
            guard let entry = answered.first(where: { $0.key == setting.key }) else { return nil }
            let custom = setting.customName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return (custom.isEmpty ? setting.key : custom, entry)
        }
    }

    private static func isBlank(_ value: String) -> Bool {
        value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
