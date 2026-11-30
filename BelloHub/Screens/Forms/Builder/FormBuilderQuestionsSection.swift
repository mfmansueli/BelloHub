//
//  FormBuilderQuestionsSection.swift
//  BelloHub
//

import SwiftUI

/// The builder's questions: "1. How has your skin felt?" with "One choice · Required · adds points" under it, what to
/// fix after a save that could not go, and "+ Add question". Each row opens the question editor; read-only rows open
/// nothing.
struct FormBuilderQuestionsSection: View {
    let viewModel: FormBuilderViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(title: "formBuilder.section.questions") {
            ListCard(dividerInset: Spacing.md) {
                ForEach(Array(viewModel.draft.questions.enumerated()), id: \.element.id) { index, question in
                    if viewModel.isReadOnly {
                        row(question, number: index + 1)
                    } else {
                        Button { viewModel.edit(question) } label: { row(question, number: index + 1) }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("formBuilder.question.\(index + 1)")
                    }
                }
                if viewModel.canAddQuestion, !viewModel.isReadOnly {
                    Button(action: viewModel.addQuestion) {
                        AddRowLabel(title: "formBuilder.addQuestion").padding(.horizontal, Spacing.md)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("formBuilder.addQuestion")
                }
            }
        }
    }

    private func row(_ question: CustomFormQuestion, number: Int) -> some View {
        let text = question.text
        return ListRowContent(
            title: Text(LocalizedStringResource("formBuilder.question.number", defaultValue: "\(number). \(text)")),
            titleFont: Typography.body, accessories: viewModel.isReadOnly ? [] : [.chevron]
        ) {
            EmptyView()
        } details: {
            Text(verbatim: FormsWording.questionSummary(question, in: viewModel.draft, locale: locale))
            if viewModel.hasIssue(question: question.id), let problem = CustomFormRules.issue(of: question) {
                Text(FormsWording.issue(problem)).foregroundStyle(Palette.coralText)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(minHeight: Spacing.gloveTarget)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
