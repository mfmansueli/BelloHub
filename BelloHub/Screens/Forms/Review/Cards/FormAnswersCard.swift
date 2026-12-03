//
//  FormAnswersCard.swift
//  BelloHub
//

import SwiftUI

/// "Questions and answers" (FORMS-C, D133): every question of the version the client answered, in order and
/// numbered, with what the client answered ("No answer" when there is none) and "(optional)" on
/// the ones she did not require. Read-only: the client's answers are never rewritten.
struct FormAnswersCard: View {
    let rows: [FormReviewContent.AnswerRow]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 { Divider().overlay(Palette.hairline).padding(.leading, Spacing.md) }
                answerRow(row)
            }
        }
        .belloCard(cornerRadius: Radius.card)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formReview.answers")
    }

    private func answerRow(_ row: FormReviewContent.AnswerRow) -> some View {
        let number = row.number
        let question = row.question
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            Group {
                if row.isOptional {
                    Text(LocalizedStringResource(
                        "formReview.answers.questionOptional", defaultValue: "\(number). \(question) (optional)"
                    ))
                } else {
                    Text(LocalizedStringResource(
                        "formReview.answers.question", defaultValue: "\(number). \(question)"
                    ))
                }
            }
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            if let answer = row.answer {
                Text(verbatim: answer)
                    .font(Typography.calloutStrong)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("formReview.noAnswer")
                    .font(Typography.calloutStrong)
                    .foregroundStyle(Palette.ink)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.answer.\(row.id.uuidString)")
    }
}
