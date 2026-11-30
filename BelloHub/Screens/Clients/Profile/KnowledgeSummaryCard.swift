//
//  KnowledgeSummaryCard.swift
//  BelloHub
//

import SwiftUI

/// "O que lembrar" on the record (D128): what she knows about this client, one row each, in her own words. The note,
/// allergies, sensitivities, preferences and frequent requests as quiet chips (allergies and sensitivities in the
/// careful wash), then her own client fields with this client's answer. A list with nothing yet says "Add" and opens
/// the editor; an empty client field says "Fill in" and opens its own small sheet. Only she sees it.
struct KnowledgeSummaryCard: View {
    let client: Client
    var fields: [ClientFieldRows.Row] = []
    var formatters: Formatters?
    var onEdit: () -> Void = {}
    var onFill: (ClientFieldRows.Row) -> Void = { _ in }

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            noteRow
            ForEach(KnowledgeSection.allCases) { section in listRow(section) }
            ForEach(fields) { field in fieldRow(field) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientProfile.knowledge")
    }

    // MARK: - Rows

    @ViewBuilder
    private var noteRow: some View {
        if let note = client.importantNote, !note.isEmpty {
            row(title: Text("clientRecord.remember.note"), identifier: "clientProfile.knowledge.note") {
                Text(verbatim: note)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            emptyRow(title: Text("clientRecord.remember.note"), action: "clientRecord.remember.add",
                     identifier: "clientProfile.knowledge.note", perform: onEdit)
        }
    }

    @ViewBuilder
    private func listRow(_ section: KnowledgeSection) -> some View {
        let entries = section.entries(of: client)
        if entries.isEmpty {
            emptyRow(title: Text(section.title), action: "clientRecord.remember.add",
                     identifier: "clientProfile.knowledge.\(section.rawValue)", perform: onEdit)
        } else {
            row(title: Text(section.title), identifier: "clientProfile.knowledge.\(section.rawValue)") {
                FlowLayout {
                    ForEach(entries, id: \.self) { entry in chip(entry, section: section) }
                }
            }
        }
    }

    @ViewBuilder
    private func fieldRow(_ field: ClientFieldRows.Row) -> some View {
        if let entry = field.entry, let formatters {
            Button { onFill(field) } label: {
                row(title: Text(verbatim: field.name), identifier: nil) {
                    Text(verbatim: RecordEntryText.text(entry, formatters: formatters, locale: locale))
                        .font(Typography.body)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text("clientRecord.remember.field.editHint"))
            .accessibilityIdentifier("clientProfile.knowledge.field.\(field.key)")
        } else {
            emptyRow(title: Text(verbatim: field.name), action: "clientRecord.remember.fill",
                     identifier: "clientProfile.knowledge.field.\(field.key)", perform: { onFill(field) })
        }
    }

    private func row(title: Text, identifier: String?, @ViewBuilder value: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            title
                .font(Typography.footnoteStrong)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            value()
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier ?? "")
    }

    /// A row with nothing yet: the name, and the one step that fills it, as a link the size of a finger.
    private func emptyRow(
        title: Text, action: LocalizedStringKey, identifier: String, perform: @escaping () -> Void
    ) -> some View {
        LabelValueLayout(spacing: Spacing.md) {
            title
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: perform) { Text(action) }
                .buttonStyle(.belloLink)
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier("\(identifier).add")
        }
        .padding(.horizontal, Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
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
