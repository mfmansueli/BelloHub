//
//  FormAnswersLine.swift
//  BelloHub
//

import SwiftUI

/// Every question of the version the client answered, on one line (D163, F1), with Filter at the top: all, or only what
/// changed, and which earlier answer to compare with. Read only: the client's answers are never rewritten.
struct FormAnswersLine: View {
    let lines: [FormAnswerLine]
    var shows = FormAnswerShows.all
    /// The filter menu; nil where there is nothing to filter (a first answer).
    var filter: AnyView?
    var keptQuestionIDs: Set<UUID> = []
    /// Nil hides "Always remember" (the read only copy in its own sheet).
    var rememberTitle: LocalizedStringKey?
    var onRemember: (UUID) -> Void = { _ in }

    @Environment(\.locale) private var locale

    var body: some View {
        let shown = FormAnswerLine.shown(lines, shows)
        let remember = rememberTitle == nil ? nil : FormAnswerLine.offersRemember(lines, kept: keptQuestionIDs)
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                title: Text(shows == .changed ? "formReview.filter.changed" : "formReview.answers.title"),
                trailing: filter.map { .control($0) } ?? .none
            )
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(shown.enumerated()), id: \.element.id) { index, line in
                    FormAnswerLineRow(
                        line: line, isLast: index == shown.count - 1, isKept: keptQuestionIDs.contains(line.id),
                        rememberTitle: line.id == remember ? rememberTitle : nil,
                        onRemember: { onRemember(line.id) }
                    )
                    .motionRow()
                }
                if shows == .changed { leftOut }
            }
            .motionRows(ids: shown.map(\.id))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("formReview.answers")
        }
    }

    private var leftOut: some View {
        let count = FormAnswerLine.sameCount(lines)
        return Text(LocalizedStringResource(
            "formReview.sameCount", defaultValue: "\(count) answers stayed the same."
        ))
        .font(Typography.meta)
        .foregroundStyle(Palette.ink2)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, Spacing.md)
        .accessibilityIdentifier("formReview.sameCount")
    }
}
