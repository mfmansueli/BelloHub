//
//  VisitAnswersLine.swift
//  BelloHub
//

import SwiftUI

/// What a visit's record says, on its line, read only (D163, V1): the same line she filled in, each answer as it reads
/// now (corrections applied). A draft also shows what is still empty.
struct VisitAnswersLine: View {
    let rows: VisitDetailRows
    /// The names of the fields still empty (a draft).
    var empty: [RecordFieldEntry] = []
    /// Her corrections after the lock: a corrected answer says when and why under it.
    var corrections: [RecordCorrection] = []
    let formatters: Formatters
    let now: Date

    private var lastID: String? {
        empty.last.map { "empty.\($0.key)" } ?? (rows.done + rows.result + rows.next).last?.id
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            group(rows.done, identifier: "visitDetail.fields.done")
            group(rows.result, identifier: "visitDetail.fields.result")
            group(rows.next, identifier: "visitDetail.fields.next")
            ForEach(empty, id: \.key) { entry in
                TimelineRow(dot: .hollow, isLast: "empty.\(entry.key)" == lastID) {
                    Text(verbatim: entry.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("visitDetail.empty.\(entry.key)")
            }
        }
    }

    @ViewBuilder
    private func group(_ rows: [VisitDetailRows.Row], identifier: String) -> some View {
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(rows) { row in
                    VisitAnswerRow(
                        row: row,
                        mark: VisitCorrectionMarks.mark(
                            fieldKey: row.fieldKey, in: corrections, now: now, calendar: formatters.calendar
                        ),
                        formatters: formatters, isLast: row.id == lastID
                    )
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(identifier)
        }
    }
}
