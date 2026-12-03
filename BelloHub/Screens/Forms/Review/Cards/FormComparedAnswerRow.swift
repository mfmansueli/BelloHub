//
//  FormComparedAnswerRow.swift
//  BelloHub
//

import SwiftUI

/// One question in both answers: "Cheeks → Forehead, Cheeks", or the answer once when it is the same.
struct FormComparedAnswerRow: View {
    let row: FormReviewContent.ComparedRow
    @Environment(\.locale) private var locale

    var body: some View {
        let none = LocalizedStringResource("formReview.noAnswer").resolved(in: locale)
        let before = row.before ?? none
        let after = row.after ?? none
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: row.question).font(Typography.meta).foregroundStyle(Palette.ink2)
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
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringResource(
            "formReview.compare.spoken", defaultValue: "\(row.question). Before: \(before). Now: \(after)."
        )))
        .accessibilityIdentifier("formReview.compare.answer.\(row.id.uuidString)")
    }
}
