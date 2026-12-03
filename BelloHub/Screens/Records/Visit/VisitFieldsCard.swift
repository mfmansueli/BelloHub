//
//  VisitFieldsCard.swift
//  BelloHub
//

import SwiftUI

/// One group of a visit's answers (10V): its title and a list card, each answer under its question, as it reads now
/// (corrections applied). A group with nothing is not shown.
struct VisitFieldsCard: View {
    let title: LocalizedStringKey
    let rows: [VisitDetailRows.Row]
    /// Her corrections after the lock: a corrected answer says when and why under it.
    var corrections: [RecordCorrection] = []
    let formatters: Formatters
    let now: Date
    let identifier: String

    var body: some View {
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.row) {
                SectionHeader(title: Text(title), placement: .inline)
                ListCard(dividerInset: Spacing.md) {
                    ForEach(rows) { row in rowView(row) }
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(identifier)
        }
    }

    private func rowView(_ row: VisitDetailRows.Row) -> some View {
        LabelOverValueRow(
            label: Text(verbatim: row.label), lockLabel: row.isPrivate ? Text("visitDetail.privateField") : nil,
            value: { value(row) }, detail: { correctedLine(row) }
        )
        .accessibilityIdentifier("visitDetail.field.\(row.id)")
    }

    /// The answer. A private field cannot be selected, so it never reaches the clipboard, which Universal Clipboard
    /// shares with her other devices (SEC-32, docs/06 §4.4); the others stay selectable to copy into a message.
    @ViewBuilder
    private func value(_ row: VisitDetailRows.Row) -> some View {
        let text = Text(verbatim: row.value)
            .foregroundStyle(row.isAttention ? Palette.coralText : Palette.ink)
        if row.isPrivate {
            text
        } else {
            text.textSelection(.enabled)
        }
    }

    @ViewBuilder
    private func correctedLine(_ row: VisitDetailRows.Row) -> some View {
        if let mark = VisitCorrectionMarks.mark(
            fieldKey: row.fieldKey, in: corrections, now: now, calendar: formatters.calendar
        ) {
            let when = formatters.daysAgo(mark.daysAgo, inSentence: true)
            Text(LocalizedStringResource(
                "visitDetail.corrected", defaultValue: "Corrected \(when) · \(BidiIsolate.wrap(mark.reason))"
            ))
        }
    }
}
