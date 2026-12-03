//
//  ClientFieldRows.swift
//  BelloHub
//

import Foundation

/// Her own client-level record fields on one client's record (D128, MORE-1's `RecordFieldPlace.client`): the fields
/// switched on over the professions she has, each with this client's answer when there is one, for "O que lembrar";
/// and the answered ones she marked for "Importante saber". An answer saved under a field she later switched off or
/// deleted is kept on the client and still read, with the name it was saved with, so nothing she wrote disappears.
/// Pure.
enum ClientFieldRows {
    struct Row: Identifiable, Hashable, Sendable {
        let key: String
        let name: String
        /// The field as her template defines it now; nil for an answer whose field is gone.
        let setting: RecordFieldSetting?
        let entry: RecordFieldEntry?
        /// The field when she switched it off: the old answer still reads, and is no longer asked (board 8P).
        var switchedOff: RecordFieldSetting?

        var id: String { key }
    }

    static func rows(client: Client, template: RecordTemplate?, professions: [ProfessionID]) -> [Row] {
        let entries = client.fieldEntries ?? []
        let settings = active(template, professions: professions)
        var rows = settings.map { setting in
            Row(key: setting.key, name: name(of: setting), setting: setting,
                entry: entries.first { $0.key == setting.key && !isBlank($0.value) })
        }
        for entry in entries where !isBlank(entry.value) && !rows.contains(where: { $0.key == entry.key }) {
            let off = template?.fields.first { $0.key == entry.key && $0.place == .client && !$0.isOn }
            rows.append(Row(key: entry.key, name: off.map(name(of:)) ?? entry.name, setting: nil, entry: entry,
                            switchedOff: off))
        }
        return rows
    }

    /// "Importante saber": her marked fields that have an answer, as label and answer, in her order.
    static func important(client: Client, template: RecordTemplate?, professions: [ProfessionID])
        -> [(label: String, entry: RecordFieldEntry)] {
        let entries = client.fieldEntries ?? []
        return (template?.importantClientFields(for: professions) ?? []).compactMap { setting in
            guard let entry = entries.first(where: { $0.key == setting.key && !isBlank($0.value) }) else { return nil }
            return (name(of: setting), entry)
        }
    }

    /// The client's entries with `entry` written for its field (an empty answer removes it).
    static func updating(_ entries: [RecordFieldEntry]?, with entry: RecordFieldEntry) -> [RecordFieldEntry] {
        var result = (entries ?? []).filter { $0.key != entry.key }
        if !isBlank(entry.value) {
            let index = (entries ?? []).firstIndex { $0.key == entry.key } ?? result.count
            result.insert(entry, at: min(index, result.count))
        }
        return result
    }

    /// The visit form's question for a client field, so a client answer is filled in with the same controls.
    static func formField(for row: Row) -> TreatmentFormField {
        let options = row.setting?.options ?? []
        let input: TreatmentFormField.Input = switch row.setting?.kind ?? row.entry?.kind ?? .text {
        case .text: .text
        case .number: .number(unit: row.setting?.unit ?? row.entry?.unit)
        case .choice: .choice(options)
        case .multiChoice: .multiChoice(options)
        case .yesNo: .yesNo
        }
        return TreatmentFormField(key: row.key, name: row.name, input: input, role: .generic)
    }

    /// The answer as the client keeps it, under the name and kind the field has now.
    static func entry(for row: Row, value: String) -> RecordFieldEntry {
        RecordFieldEntry(
            key: row.key, name: row.name, kind: row.setting?.kind ?? row.entry?.kind ?? .text,
            value: value.trimmingCharacters(in: .whitespacesAndNewlines),
            unit: row.setting?.unit ?? row.entry?.unit
        )
    }

    /// Her client fields switched on for the professions she has, each key once, in her order.
    private static func active(_ template: RecordTemplate?, professions: [ProfessionID]) -> [RecordFieldSetting] {
        var seen = Set<String>()
        return professions.flatMap { template?.clientFields(for: $0) ?? [] }
            .filter { $0.isOn && seen.insert($0.key).inserted }
    }

    /// Client fields are hers, so they carry her name; the key is a last resort that never shows in practice.
    private static func name(of setting: RecordFieldSetting) -> String {
        let custom = setting.customName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return custom.isEmpty ? setting.key : custom
    }

    private static func isBlank(_ value: String) -> Bool {
        value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
