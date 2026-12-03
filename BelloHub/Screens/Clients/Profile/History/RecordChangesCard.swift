//
//  RecordChangesCard.swift
//  BelloHub
//

import SwiftUI

/// "What changed in your records" (D128), on top of History when a field of hers reads differently now than at
/// first: the field, then "date: then → date: now", in her words. A comparison of her own records, never a verdict
/// (no better or worse, no color for good or bad). Read-only.
struct RecordChangesCard: View {
    let changes: [RecordChange]
    let formatters: Formatters
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("clientRecord.changes.title")
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(changes) { change in
                Divider().overlay(Palette.hairline)
                row(change)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.changes")
    }

    private func row(_ change: RecordChange) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: change.name)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
            Text(verbatim: line(change))
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let source = source(change) {
                Text(verbatim: source)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: spoken(change)))
        .accessibilityIdentifier("clientRecord.changes.\(change.key)")
    }

    /// "20 Aug: Oily → 12 Nov: Mixed", the arrow following the reading direction.
    private func line(_ change: RecordChange) -> String {
        let from = moment(change.from)
        let to = moment(change.to)
        return LocalizedStringResource("clientRecord.changes.line", defaultValue: "\(from) → \(to)")
            .resolved(in: locale)
    }

    private func spoken(_ change: RecordChange) -> String {
        let name = change.name
        let from = moment(change.from)
        let to = moment(change.to)
        let spoken = LocalizedStringResource(
            "clientRecord.changes.spoken", defaultValue: "\(name): from \(from) to \(to)"
        ).resolved(in: locale)
        return [spoken, source(change)].compactMap(\.self).joined(separator: ". ")
    }

    /// "Since 3 Dec, from an answer": where a change she kept from a client's answer came from.
    private func source(_ change: RecordChange) -> String? {
        guard change.isFromAnswer else { return nil }
        return RememberedLine.sinceAnswer(formatters.shortDate(change.to.date)).resolved(in: locale)
    }

    private func moment(_ moment: RecordChange.Moment) -> String {
        let value = RecordEntryText.text(moment.entry, formatters: formatters, locale: locale)
        return "\(formatters.shortDate(moment.date)): \(BidiIsolate.wrap(value))"
    }
}
