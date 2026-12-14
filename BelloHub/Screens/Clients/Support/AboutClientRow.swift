//
//  AboutClientRow.swift
//  BelloHub
//

import Foundation

/// One row of "About" a client (D161 A1): the question and what it says, or the step that fills it, and the group it
/// stands in (CV-SO1, MR-O10). Pure.
struct AboutClientRow: Identifiable {
    /// "Important to know" (allergies, sensitivities, the note and the fields she marked for it) above "What to
    /// remember" (preferences, recurring requests, her other fields).
    enum Group {
        case important
        case remember
    }

    /// What a tap opens.
    enum Target {
        case list(KnowledgeSection)
        case note
        case field(ClientFieldRows.Row)
    }

    struct Line: Identifiable {
        let id: String
        let text: String
        /// Since when.
        var notes: [String] = []
    }

    enum Value {
        case step(String)
        case lines([Line])
        /// A list of short entries, as chips.
        case chips([String])
        /// What must never be missed, in red.
        case alert(String)
    }

    let id: String
    let label: String
    let value: Value
    let target: Target
    /// Since when, for an answer kept from a form.
    var source: String?
    var isOff = false
    var group: Group = .remember

    /// Nothing to show yet: the row waits in "Add".
    var isEmpty: Bool {
        if case .step = value { true } else { false }
    }

    /// The scroll view goes to a field by its key.
    var scrollID: String {
        if case .field(let field) = target { field.key } else { id }
    }

    /// What VoiceOver adds: a row with an answer opens to edit it, a switched-off field opens the field. A row with
    /// nothing already says its step.
    var hint: LocalizedStringResource? {
        guard !isEmpty else { return nil }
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

    /// What About shows: what is filled in, and the field she just made, so it is there to fill in.
    static func shown(_ rows: [AboutClientRow], highlighted: String?) -> [AboutClientRow] {
        rows.filter { !$0.isEmpty || $0.isHighlighted(highlighted) }
    }

    /// The shown rows in their two groups, each in the order of `rows`.
    static func grouped(_ shown: [AboutClientRow]) -> (important: [AboutClientRow], remember: [AboutClientRow]) {
        (shown.filter { $0.group == .important }, shown.filter { $0.group == .remember })
    }

    /// What "Add" offers.
    static func missing(_ rows: [AboutClientRow]) -> [AboutClientRow] {
        rows.filter(\.isEmpty)
    }

    private static func list(_ section: KnowledgeSection, of client: Client, locale: Locale) -> AboutClientRow {
        let entries = section.entries(of: client)
        let filled: Value = section == .allergies
            ? .alert(entries.formatted(.list(type: .and, width: .narrow).locale(locale))) : .chips(entries)
        return AboutClientRow(
            id: section.rawValue, label: section.titleResource.resolved(in: locale),
            value: entries.isEmpty ? add(locale) : filled, target: .list(section),
            group: section == .allergies || section == .sensitivities ? .important : .remember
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
            value: lines.isEmpty ? add(locale) : .lines(lines), target: .note, group: .important
        )
    }

    private static func field(
        _ field: ClientFieldRows.Row, source: Date?, formatters: Formatters, locale: Locale
    ) -> AboutClientRow {
        let id = "field.\(field.key)"
        guard let entry = field.entry else {
            let fill = LocalizedStringResource("clientRecord.remember.fill").resolved(in: locale)
            return AboutClientRow(
                id: id, label: field.name, value: .step(fill), target: .field(field), group: group(of: field)
            )
        }
        let text = RecordEntryText.text(entry, formatters: formatters, locale: locale)
        return AboutClientRow(
            id: id, label: field.name, value: .lines([Line(id: id, text: text)]), target: .field(field),
            source: source.map { RememberedLine.sinceAnswer(formatters.shortDate($0)).resolved(in: locale) },
            isOff: field.switchedOff != nil, group: group(of: field)
        )
    }

    /// A field she marked "In Important to know" stands there; the others under "What to remember".
    private static func group(of field: ClientFieldRows.Row) -> Group {
        (field.setting ?? field.switchedOff)?.showsInImportant == true ? .important : .remember
    }

    private static func add(_ locale: Locale) -> Value {
        .step(LocalizedStringResource("clientRecord.remember.add").resolved(in: locale))
    }
}
