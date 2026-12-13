//
//  VisitAnswerRow.swift
//  BelloHub
//

import SwiftUI

/// One answer of a saved visit on its line (D163, V1). A corrected one has a pink dot, what it said before struck
/// through, and why. A private one says only she sees it.
struct VisitAnswerRow: View {
    let row: VisitDetailRows.Row
    var mark: VisitCorrectionMarks.Mark?
    let formatters: Formatters
    var isLast = false

    @Environment(\.locale) private var locale

    private var dot: TimelineDot {
        if mark != nil { return .changed }
        return row.isAttention ? .alert : .area(.clients)
    }

    var body: some View {
        TimelineRow(dot: dot, isLast: isLast) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: row.label).font(Typography.meta).foregroundStyle(Palette.ink2)
                value.font(Typography.bodyStrong)
                if let mark { corrected(mark) }
                if row.isPrivate {
                    Label { Text("visitDetail.privateField") } icon: { Image(icon: .lock) }
                        .font(Typography.footnote).foregroundStyle(Palette.ink2)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("visitDetail.field.\(row.id)")
        }
    }

    /// The answer. A private field cannot be selected, so it never reaches the clipboard, which Universal Clipboard
    /// shares with her other devices (SEC-32, docs/06 §4.4); the others stay selectable to copy into a message.
    @ViewBuilder
    private var value: some View {
        // Spoken without the isolate marks a right-to-left answer is wrapped in ("⁨Calming serum⁩").
        let text = Text(spoken: row.value, locale: locale)
            .foregroundStyle(row.isAttention ? Palette.coralText : Palette.ink)
        if row.isPrivate {
            text
        } else {
            // Selectable text exposes its raw string, isolates included ("⁨Calming serum⁩", ar W8 audit): the clean
            // label goes on again after it.
            text.textSelection(.enabled)
                .accessibilityLabel(Text(verbatim: SpokenLabel.join([row.value], locale: locale)))
        }
    }

    /// The value before, as she reads it: several answers on one line, yes and no in her language.
    private func shown(_ old: String) -> String {
        switch old {
        case RecordFieldEntry.yes:
            LocalizedStringResource("health.answer.yes", defaultValue: "Yes").resolved(in: locale)
        case RecordFieldEntry.no:
            LocalizedStringResource("health.answer.no", defaultValue: "No").resolved(in: locale)
        default:
            formatters.list(old.components(separatedBy: RecordFieldEntry.optionSeparator))
        }
    }

    private func corrected(_ mark: VisitCorrectionMarks.Mark) -> some View {
        let when = formatters.daysAgo(mark.daysAgo, inSentence: true)
        let words = LocalizedStringResource(
            "visitDetail.corrected", defaultValue: "Corrected \(when) · \(BidiIsolate.wrap(mark.reason))"
        ).resolved(in: locale)
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            if let old = mark.oldValue {
                // Spoken clean too: XCUITest still reached the hidden line with its isolates (ar, W8 audit).
                Text(spoken: shown(old), locale: locale).strikethrough().accessibilityHidden(true)
            }
            Text(spoken: words, locale: locale)
        }
        .font(Typography.footnote)
        .foregroundStyle(Palette.ink2)
    }
}
