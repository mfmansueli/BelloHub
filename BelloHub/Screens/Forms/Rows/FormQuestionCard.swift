//
//  FormQuestionCard.swift
//  BelloHub
//

import SwiftUI

/// One question of the builder (D163, F5): its number, what it asks, how it is answered and, without opening it, its
/// answers with the points each adds. Points show beside the answers only with a single score.
struct FormQuestionCard: View {
    let question: CustomFormQuestion
    let form: CustomForm
    let number: Int
    let showsIssue: Bool
    var isReadOnly = false

    @Environment(\.locale) private var locale

    var body: some View {
        ListRowContent(
            title: Text(verbatim: question.text), accessories: isReadOnly ? [] : [.chevron], leadingIsGlyph: true
        ) {
            NumberBadge(number: number)
        } details: {
            Text(verbatim: FormsWording.questionSummary(question, in: form, locale: locale))
            if showsIssue, let problem = CustomFormRules.issue(of: question) {
                Text(FormsWording.issue(problem)).foregroundStyle(Palette.coralText)
            }
        } badges: {
            ForEach(answers, id: \.id) { answer in
                HStack(spacing: Spacing.xs) {
                    Text(verbatim: answer.words).font(Typography.meta).foregroundStyle(Palette.ink)
                    if let points = answer.points {
                        Text(points, format: .number)
                            .font(Typography.metaStrong)
                            .foregroundStyle(IconTile.Area.forms.icon)
                    }
                }
                .padding(.trailing, Spacing.xs)
            }
        }
        .padding(Spacing.md)
        .frame(minHeight: Spacing.gloveTarget)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private struct Answer {
        let id: UUID
        let words: String
        let points: Int?
    }

    private var answers: [Answer] {
        guard question.kind.hasOptions else { return [] }
        let score = form.scoresPoints && question.kind.canScore && form.indicators.count == 1
            ? form.indicators.first : nil
        return question.options.map { option in
            Answer(
                id: option.id, words: FormsWording.optionText(id: option.id, text: option.text, locale: locale),
                points: score.map { option.points(for: $0.id) }
            )
        }
    }
}
