//
//  AboutClientCard.swift
//  BelloHub
//

import SwiftUI

/// About a client (14C): what is always true, one row each. Tapping a row corrects it; a row with nothing says the one
/// step that fills it. Her own fields come after, then "New field".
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

    private var title: LocalizedStringResource {
        LocalizedStringResource("clientRecord.about.title", defaultValue: "About \(client.firstName)")
    }

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            header
            ForEach(KnowledgeSection.allCases) { section in listRow(section) }
            noteRow
            ForEach(fields) { field in fieldRow(field) }
            newFieldRow
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientProfile.knowledge")
    }

    // MARK: - Rows

    private var header: some View {
        ListRowContent(title: Text(title.localized(in: locale)), titleIsHeader: true) {
            IconTile(icon: .user, tint: .peach)
        } details: {
            Text("clientRecord.about.subtitle")
        } badges: {
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientProfile.knowledge.header")
    }

    @ViewBuilder
    private func listRow(_ section: KnowledgeSection) -> some View {
        let entries = section.entries(of: client)
        let identifier = "clientProfile.knowledge.\(section.rawValue)"
        if entries.isEmpty {
            emptyRow(Text(section.title), step: "clientRecord.remember.add", identifier: identifier,
                     action: actions.editLists)
        } else {
            row(Text(section.title), identifier: identifier, action: actions.editLists) {
                FlowLayout {
                    ForEach(entries, id: \.self) { entry in chip(entry, section: section) }
                }
            }
        }
    }

    @ViewBuilder
    private var noteRow: some View {
        let items = RememberedLines.items(of: client)
        let identifier = "clientProfile.knowledge.note"
        if items.isEmpty {
            emptyRow(Text("clientRecord.remember.note"), step: "clientRecord.remember.add", identifier: identifier,
                     action: actions.editNote)
        } else {
            row(Text("clientRecord.remember.note"), identifier: identifier, action: actions.editNote) {
                ForEach(items) { item in noteLine(item) }
            }
        }
    }

    private func noteLine(_ item: RememberedLines.Item) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            value(Text(verbatim: item.text))
            if case .line(let line) = item {
                Text(spoken: line.since(formatters: formatters), locale: locale)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
            }
        }
    }

    @ViewBuilder
    private func fieldRow(_ field: ClientFieldRows.Row) -> some View {
        let identifier = "clientProfile.knowledge.field.\(field.key)"
        Group {
            if let entry = field.entry {
                row(Text(verbatim: field.name), identifier: identifier, action: { actions.open(field) }, content: {
                    value(Text(verbatim: RecordEntryText.text(entry, formatters: formatters, locale: locale)))
                    if let day = fieldSources[field.key].map(formatters.shortDate) {
                        Text(spoken: RememberedLine.sinceAnswer(day), locale: locale)
                            .font(Typography.footnote)
                            .foregroundStyle(Palette.ink2)
                    }
                    if field.switchedOff != nil {
                        Text("clientRecord.about.fieldOff")
                            .font(Typography.footnote)
                            .foregroundStyle(Palette.ink2)
                    }
                })
                .accessibilityHint(Text(field.switchedOff == nil
                    ? "clientRecord.about.editHint" : "clientRecord.about.fieldOff.hint"))
            } else {
                emptyRow(Text(verbatim: field.name), step: "clientRecord.remember.fill", identifier: identifier,
                         action: { actions.open(field) })
            }
        }
        .background { if field.key == highlightedField { Rectangle().fill(Palette.peachWash) } }
        .id(field.key)
    }

    private var newFieldRow: some View {
        Button(action: actions.newField) {
            AddRowLabel(title: "clientRecord.remember.newField")
                .padding(.horizontal, Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("clientRecord.remember.newField")
    }

    // MARK: - Pieces

    private func row(
        _ title: Text, identifier: String, action: @escaping () -> Void, @ViewBuilder content: () -> some View
    ) -> some View {
        Button(action: action) { rowLabel(title, content: content) }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientRecord.about.editHint"))
        .accessibilityIdentifier(identifier)
    }

    /// A row with nothing yet: the name, and the step that fills it. The whole row is the button. At the accessibility
    /// sizes it takes the look of a filled row, whose smaller name fits the longest word whole ("Empfindlichkeiten").
    private func emptyRow(
        _ title: Text, step: LocalizedStringKey, identifier: String, action: @escaping () -> Void
    ) -> some View {
        let stepText = Text(step).font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
        return Button(action: action) {
            if dynamicTypeSize.isAccessibilitySize {
                rowLabel(title) { stepText }
            } else {
                LabeledValueRow(label: title) { stepText }.contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    private func rowLabel(_ title: Text, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            title
                .font(Typography.footnoteStrong)
                .foregroundStyle(Palette.ink2)
            content()
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func value(_ text: Text) -> some View {
        text.font(Typography.body).foregroundStyle(Palette.ink)
    }

    /// Allergies and sensitivities are the ones to be careful about, so they take the rose wash; the rest are quiet.
    private func chip(_ entry: String, section: KnowledgeSection) -> some View {
        let isCareful = section == .allergies || section == .sensitivities
        return Text(verbatim: entry)
            .font(Typography.meta)
            .foregroundStyle(isCareful ? Palette.roseDeepText : Palette.ink)
            .padding(.horizontal, Spacing.row)
            .frame(minHeight: 32)
            .background(isCareful ? Palette.roseWash : Palette.sunken, in: Capsule())
    }
}
