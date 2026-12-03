//
//  FormRememberAnswerSection.swift
//  BelloHub
//

import SwiftUI

/// The answer she is keeping, with "Change" at its end (a menu of the answered questions).
struct FormRememberAnswerSection: View {
    @Binding var questionID: UUID?
    let questions: [CustomFormQuestion]
    let answer: String
    let question: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: "formRemember.answer", placement: .inline)
            RowWithEnd(title: answer) {
                ListRowContent(title: Text(verbatim: answer)) {
                    EmptyView()
                } details: {
                    Text(verbatim: question)
                }
            } end: {
                if questions.count > 1 { change }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard()
        }
    }

    private var change: some View {
        Menu {
            Picker(selection: $questionID) {
                ForEach(questions) { question in
                    Text(verbatim: question.text).tag(Optional(question.id))
                }
            } label: { Text("formRemember.answer") }
        } label: {
            // A menu's label does not take the link style: its font and color are set here.
            Text("formRemember.change")
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.roseText)
                .frame(minHeight: Spacing.touchTarget)
        }
        // "Change" alone says nothing: the name says what, and the question it is about follows.
        .accessibilityLabel(Text("formRemember.changeAnswer"))
        .accessibilityValue(Text(verbatim: question))
        .accessibilityIdentifier("formRemember.changeAnswer")
    }
}
