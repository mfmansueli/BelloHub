//
//  FormComparedAnswerRow.swift
//  BelloHub
//

import SwiftUI

/// One question in both answers: "Cheeks → Forehead, Cheeks", or the answer once when it is the same. When she rewrote
/// the question or the answer between the two, the earlier words stay under it: never shown as the same silently.
struct FormComparedAnswerRow: View {
    let row: FormReviewContent.ComparedRow
    @Environment(\.locale) private var locale

    var body: some View {
        let none = LocalizedStringResource("formReview.noAnswer").resolved(in: locale)
        let before = row.before ?? none
        let after = row.after ?? none
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: row.question).font(Typography.meta).foregroundStyle(Palette.ink2)
            if let earlierQuestion { note(earlierQuestion) }
            Group {
                if row.isSame {
                    Text(LocalizedStringResource("formReview.compare.same", defaultValue: "Same: \(after)"))
                } else {
                    Text(LocalizedStringResource(
                        "formReview.compare.changed",
                        defaultValue: "\(BidiIsolate.wrap(before)) → \(BidiIsolate.wrap(after))"
                    ))
                    // With the screen, not with the first letter: in Arabic, answers in Latin letters put the new one
                    // where the old one is read.
                    .writingDirection(strategy: .layoutBased)
                }
            }
            .font(Typography.calloutStrong)
            .foregroundStyle(Palette.ink)
            if let earlierAnswer { note(earlierAnswer) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: spoken(before: before, after: after)))
        .accessibilityIdentifier("formReview.compare.answer.\(row.id.uuidString)")
    }

    private func note(_ text: String) -> some View {
        Text(verbatim: text)
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
    }

    private var earlierQuestion: String? {
        row.earlierQuestion.map { words in
            LocalizedStringResource(
                "formReview.compare.earlierQuestion",
                defaultValue: "You reworded this question. Before: \(BidiIsolate.wrap(words))"
            ).resolved(in: locale)
        }
    }

    private var earlierAnswer: String? {
        guard row.answerReworded, let before = row.before else { return nil }
        return LocalizedStringResource(
            "formReview.compare.earlierAnswer",
            defaultValue: "You reworded this answer. Before: \(BidiIsolate.wrap(before))"
        ).resolved(in: locale)
    }

    private func spoken(before: String, after: String) -> String {
        let both = LocalizedStringResource(
            "formReview.compare.spoken", defaultValue: "\(row.question). Before: \(before). Now: \(after)."
        ).resolved(in: locale)
        return [both, earlierQuestion, earlierAnswer].compactMap(\.self).joined(separator: " ")
    }
}
