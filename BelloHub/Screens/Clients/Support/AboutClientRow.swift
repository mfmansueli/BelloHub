//
//  AboutClientRow.swift
//  BelloHub
//

import Foundation

/// One row of "About" a client (14C): the question and what it says, or the step that fills it. Pure.
struct AboutClientRow: Identifiable {
    /// What a tap opens.
    enum Target {
        case lists
        case note
        case field(ClientFieldRows.Row)
    }

    struct Line: Identifiable {
        let id: String
        let text: String
        /// Since when, or that the field is switched off.
        var notes: [String] = []
    }

    enum Value {
        case step(String)
        case lines([Line])
    }

    let id: String
    let label: String
    let value: Value
    let target: Target
    var isOff = false

    /// The scroll view goes to a field by its key.
    var scrollID: String {
        if case .field(let field) = target { field.key } else { id }
    }

    /// Every text of the value, to measure its column.
    var words: [String] {
        switch value {
        case .step(let words): [words]
        case .lines(let lines): lines.map(\.text)
        }
    }

    /// What VoiceOver adds: a row with an answer opens to edit it, a switched-off field opens the field. A row with
    /// nothing already says its step.
    var hint: LocalizedStringResource? {
        guard case .lines = value else { return nil }
        return isOff ? "clientRecord.about.fieldOff.hint" : "clientRecord.about.editHint"
    }

    func isHighlighted(_ key: String?) -> Bool {
        if case .field(let field) = target { field.key == key } else { false }
    }
}

// MARK: - The rows

extension AboutClientRow {
    static func rows(
        client: Client, fields: [ClientFieldRows.Row], fieldSources: [String: Date], formatters: Formatters,
        locale: Locale
    ) -> [AboutClientRow] {
        KnowledgeSection.allCases.map { list($0, of: client, locale: locale) }
            + [note(of: client, formatters: formatters, locale: locale)]
            + fields.map { field($0, source: fieldSources[$0.key], formatters: formatters, locale: locale) }
    }

    private static func list(_ section: KnowledgeSection, of client: Client, locale: Locale) -> AboutClientRow {
        let entries = section.entries(of: client)
        let text = entries.formatted(.list(type: .and, width: .narrow).locale(locale))
        return AboutClientRow(
            id: section.rawValue, label: section.titleResource.resolved(in: locale),
            value: entries.isEmpty ? add(locale) : .lines([Line(id: section.rawValue, text: text)]), target: .lists
        )
    }

    private static func note(of client: Client, formatters: Formatters, locale: Locale) -> AboutClientRow {
        let lines = RememberedLines.items(of: client).map { item in
            if case .line(let line) = item {
                Line(id: item.id, text: item.text, notes: [line.sinceText(formatters: formatters, locale: locale)])
            } else {
                Line(id: item.id, text: item.text)
            }
        }
        return AboutClientRow(
            id: "note", label: LocalizedStringResource("clientRecord.remember.note").resolved(in: locale),
            value: lines.isEmpty ? add(locale) : .lines(lines), target: .note
        )
    }

    private static func field(
        _ field: ClientFieldRows.Row, source: Date?, formatters: Formatters, locale: Locale
    ) -> AboutClientRow {
        let id = "field.\(field.key)"
        guard let entry = field.entry else {
            let fill = LocalizedStringResource("clientRecord.remember.fill").resolved(in: locale)
            return AboutClientRow(id: id, label: field.name, value: .step(fill), target: .field(field))
        }
        let isOff = field.switchedOff != nil
        let notes = [
            source.map { RememberedLine.sinceAnswer(formatters.shortDate($0)).resolved(in: locale) },
            isOff ? LocalizedStringResource("clientRecord.about.fieldOff").resolved(in: locale) : nil
        ].compactMap { $0 }
        let text = RecordEntryText.text(entry, formatters: formatters, locale: locale)
        return AboutClientRow(
            id: id, label: field.name, value: .lines([Line(id: id, text: text, notes: notes)]),
            target: .field(field), isOff: isOff
        )
    }

    private static func add(_ locale: Locale) -> Value {
        .step(LocalizedStringResource("clientRecord.remember.add").resolved(in: locale))
    }
}
