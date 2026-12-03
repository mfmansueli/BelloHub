//
//  FormBuilderQuestionsSection.swift
//  BelloHub
//

import SwiftUI

/// Her questions in the order the client answers them. A tap edits one; holding it moves, duplicates or deletes it;
/// "Reorder" opens the list to drag.
struct FormBuilderQuestionsSection: View {
    let viewModel: FormBuilderViewModel
    @State private var removal: RemovalRequest<CustomFormQuestion>?
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(FormsService.self) private var forms: FormsService?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: title, trailing: reorder, placement: .inline, identifier: "formBuilder.questions")
            if viewModel.needsFirstQuestion {
                empty
            } else {
                list
            }
        }
    }

    // MARK: - Parts

    private var title: Text {
        let count = viewModel.draft.questions.count
        guard count > 0 else { return Text("formBuilder.section.questions") }
        return Text(LocalizedStringResource("formBuilder.questions.count", defaultValue: "Questions (\(count))"))
    }

    private var reorder: SectionHeader.Trailing {
        guard viewModel.canReorder else { return .none }
        return .action(Text("formOrder.action"), identifier: "formBuilder.reorder") { viewModel.showsOrder = true }
    }

    private var list: some View {
        ListCard(dividerInset: Spacing.md) {
            ForEach(Array(viewModel.draft.questions.enumerated()), id: \.element.id) { index, question in
                if viewModel.isReadOnly {
                    row(question, number: index + 1)
                } else {
                    editableRow(question, index: index)
                }
            }
            if viewModel.canAddQuestion, !viewModel.isReadOnly { addRow }
        }
        .removalDialog(
            $removal, anchor: .row { (request: RemovalRequest<CustomFormQuestion>) in request.item.id },
            title: { _, _ in Text("formQuestion.delete.confirm") },
            identifier: "formBuilder.deleteConfirm", onConfirm: { question, _ in viewModel.deleteQuestion(question.id) }
        )
    }

    private func editableRow(_ question: CustomFormQuestion, index: Int) -> some View {
        Button { viewModel.edit(question) } label: { row(question, number: index + 1) }
            .buttonStyle(.plain)
            .reorderActions(
                index: index, count: viewModel.draft.questions.count, move: viewModel.moveQuestions,
                rowActions: {
                    if viewModel.canAddQuestion {
                        Button { viewModel.duplicateQuestion(question.id) } label: {
                            Label { Text("formQuestion.duplicate") } icon: { Image(icon: .copy) }
                        }
                        .accessibilityIdentifier("formBuilder.duplicateQuestion")
                    }
                    Button(role: .destructive) { removal = .delete(question) } label: {
                        Label { Text("formQuestion.delete") } icon: { Image(icon: .trash) }
                    }
                    .accessibilityIdentifier("formBuilder.deleteQuestion")
                }
            )
            .confirmationRow(question.id)
            .accessibilityIdentifier("formBuilder.question.\(index + 1)")
    }

    private var addRow: some View {
        Button(action: viewModel.addQuestion) {
            AddRowLabel(title: "formBuilder.addQuestion").padding(.horizontal, Spacing.md)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("formBuilder.addQuestion")
    }

    /// No question yet: what that stops, and the two ways on.
    private var empty: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            InlineNotice(
                style: .warning, title: "formBuilder.noQuestions.title", message: "formBuilder.noQuestions.message"
            )
                .accessibilityIdentifier("formBuilder.noQuestions")
            Button(action: viewModel.addQuestion) {
                Label { Text("formBuilder.addQuestion") } icon: { Image(icon: .plus) }
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("formBuilder.addQuestion")
            if !templates.isEmpty {
                Menu {
                    FormTemplateMenuItems(templates: templates, onPick: viewModel.use)
                } label: {
                    // A menu's label does not take the link style: its font and color are set here.
                    Text("formBuilder.useTemplate")
                        .font(Typography.metaStrong)
                        .foregroundStyle(Palette.roseText)
                        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
                }
                .accessibilityIdentifier("formBuilder.useTemplate")
            }
        }
    }

    private var templates: [FormTemplate] {
        forms?.templates(
            for: profile?.profile?.professions ?? [], localization: AppLocalization(locale: locale)
        ) ?? []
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
