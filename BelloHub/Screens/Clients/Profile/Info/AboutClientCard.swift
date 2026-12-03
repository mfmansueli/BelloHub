//
//  AboutClientCard.swift
//  BelloHub
//

import SwiftUI

/// About a client (14C): what is always true, as a table of two columns, the question and what it says. Tapping a row
/// corrects it; a row with nothing says the one step that fills it. Her own fields come after, then "New field".
struct AboutClientCard: View {
    let client: Client
    var fields: [ClientFieldRows.Row] = []
    /// The day a field was kept from a client's answer, by key.
    var fieldSources: [String: Date] = [:]
    let formatters: Formatters
    /// The field she just made or filled in, marked on screen.
    var highlightedField: String?
    let actions: AboutClientActions

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.legibilityWeight) private var legibilityWeight
    @ScaledMetric(relativeTo: .subheadline) private var labelWidth: CGFloat = 112

    private static let labelFont = Typography.meta
    private static let valueFont = Typography.calloutStrong

    private var title: LocalizedStringResource {
        LocalizedStringResource("clientRecord.about.title", defaultValue: "About \(client.firstName)")
    }

    private var rows: [AboutClientRow] {
        AboutClientRow.rows(
            client: client, fields: fields, fieldSources: fieldSources, formatters: formatters, locale: locale
        )
    }

    var body: some View {
        let rows = rows
        let columns = columns(for: rows)
        VStack(alignment: .leading, spacing: Spacing.row) {
            header
            ListCard(dividerInset: Spacing.md) {
                ForEach(rows) { row in rowView(row, columns: columns) }
                newFieldRow
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientProfile.knowledge")
    }

    private func columns(for rows: [AboutClientRow]) -> ValueTableColumns {
        ValueTableColumns(
            labels: rows.map(\.label), values: rows.flatMap(\.words), width: labelWidth, labelFont: Self.labelFont,
            valueFont: Self.valueFont, dynamicTypeSize: dynamicTypeSize, legibilityWeight: legibilityWeight
        )
    }

    // MARK: - Parts

    private var header: some View {
        ListRowContent(
            title: Text(title.localized(in: locale)), titleFont: Typography.subtitle, titleIsHeader: true
        ) {
            IconTile(icon: .user, area: .clients)
        } details: {
            Text("clientRecord.about.subtitle")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientProfile.knowledge.header")
    }

    /// The whole row is the button.
    private func rowView(_ row: AboutClientRow, columns: ValueTableColumns) -> some View {
        Button { perform(row.target) } label: {
            ValueTableLayout(columns: columns) {
                Text(verbatim: row.label)
                    .font(Self.labelFont)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                value(row)
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(row.hint.map { Text($0) } ?? Text(verbatim: ""))
        .accessibilityIdentifier("clientProfile.knowledge.\(row.id)")
        .background { if row.isHighlighted(highlightedField) { Rectangle().fill(Palette.roseWash) } }
        .id(row.scrollID)
    }

    @ViewBuilder
    private func value(_ row: AboutClientRow) -> some View {
        switch row.value {
        case .step(let words):
            Text(verbatim: words)
                .font(Self.valueFont)
                .foregroundStyle(Palette.roseText)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        case .lines(let lines):
            VStack(alignment: .leading, spacing: Spacing.xs) {
                ForEach(lines) { line in lineView(line, isOff: row.isOff) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func lineView(_ line: AboutClientRow.Line, isOff: Bool) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: line.text)
                .font(Self.valueFont)
                .foregroundStyle(isOff ? Palette.ink2 : Palette.ink)
            ForEach(line.notes, id: \.self) { note in
                Text(spoken: note, locale: locale).font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var newFieldRow: some View {
        Button(action: actions.newField) {
            AddRowLabel(title: "clientRecord.remember.newField")
                .padding(.horizontal, Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("clientRecord.remember.newField")
    }

    private func perform(_ target: AboutClientRow.Target) {
        switch target {
        case .lists: actions.editLists()
        case .note: actions.editNote()
        case .field(let field): actions.open(field)
        }
    }
}
