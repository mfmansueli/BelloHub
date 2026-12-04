//
//  FormTestReviewView.swift
//  BelloHub
//

import SwiftUI

/// "Check your answers": every question with what was answered and Change, as on the client's page before sending.
struct FormTestReviewView: View {
    @Binding var run: FormTestRun
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("formTest.review.title")
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("formTest.review.title")
                ListCard(dividerInset: Spacing.md) {
                    ForEach(Array(run.page.questions.enumerated()), id: \.element.id) { index, question in
                        row(question, index: index)
                    }
                }
                .environment(\.isOnMist, false)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formTest.review")
        .safeAreaInset(edge: .bottom) {
            FormTestFooter(title: "formTest.seeResult", identifier: "formTest.seeResult") { run.goOn(locale: locale) }
        }
    }

    private func row(_ question: PublicForm.Question, index: Int) -> some View {
        let answer = words(for: question)
        return RowWithEnd(title: answer) {
            ListRowContent(title: Text(verbatim: answer)) {
                EmptyView()
            } details: {
                Text(verbatim: question.text)
            }
        } end: {
            Button { run.change(index) } label: {
                Text("formRemember.change").frame(minHeight: Spacing.touchTarget)
            }
            .buttonStyle(.belloLink)
            .accessibilityLabel(Text(LocalizedStringResource(
                "formTest.review.change", defaultValue: "Change: \(question.text)"
            )))
            .accessibilityIdentifier("formTest.change.\(index + 1)")
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
    }

    /// The answer as it will be read; "No answer" for an optional question left empty.
    private func words(for question: PublicForm.Question) -> String {
        let none = LocalizedStringResource("formReview.noAnswer").resolved(in: locale)
        guard let full = run.form.question(question.id) else { return none }
        let value = run.answers(locale: locale).first { $0.questionID == question.id }?.value
        return FormReviewContent.answerText(
            value, question: full, words: FormsWording.reviewWords(locale: locale)
        ) ?? none
    }
}
