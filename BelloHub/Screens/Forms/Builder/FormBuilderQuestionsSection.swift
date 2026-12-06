//
//  FormBuilderQuestionsSection.swift
//  BelloHub
//

import SwiftUI

/// Her questions, photo requests and file requests in the order the client meets them, each with its kind's icon and
/// color (D188; canvas formularios-refino item 3). A tap edits one; holding it moves, duplicates or deletes it;
/// "Reorder" opens the list to drag; "Add" opens the same three choices as the empty form's tiles. An empty form shows
/// those tiles with no warning; "At least one question" shows only after she tried to save it (B5).
struct FormBuilderQuestionsSection: View {
    let viewModel: FormBuilderViewModel
    @State private var removal: RemovalRequest<CustomFormQuestion>?

    private static let dash = StrokeStyle(lineWidth: 1, dash: [5, 4])

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if viewModel.needsFirstQuestion {
                if viewModel.showsEmptyWarning { emptyWarning }
                FormBuilderAddTiles(viewModel: viewModel)
            } else {
                SectionHeader(title: title, trailing: reorder, placement: .inline, identifier: "formBuilder.questions")
                list
                if !viewModel.isReadOnly, FormItemKind.allCases.contains(where: viewModel.canAdd) { addMenu }
            }
        }
    }

    // MARK: - Parts

    /// "4 items": questions, photos and files together.
    private var title: Text {
        let count = viewModel.draft.questions.count
        return Text(LocalizedStringResource("formBuilder.items.count", defaultValue: "\(count) items"))
    }

    private var reorder: SectionHeader.Trailing {
        guard viewModel.canReorder else { return .none }
        return .action(Text("formOrder.action"), identifier: "formBuilder.reorder") { viewModel.showsOrder = true }
    }

    private var list: some View {
        VStack(spacing: Spacing.row) {
            ForEach(Array(viewModel.draft.questions.enumerated()), id: \.element.id) { index, question in
                ListCard {
                    if viewModel.isReadOnly {
                        row(question, number: index + 1)
                    } else {
                        editableRow(question, index: index)
                    }
                }
                .environment(\.isOnMist, false)
                .motionRow()
            }
        }
        .motionRows(ids: viewModel.draft.questions.map(\.id))
        .removalDialog(
            $removal, anchor: .row { (request: RemovalRequest<CustomFormQuestion>) in request.item.id },
            title: { _, _ in Text("formQuestion.delete.confirm") },
            identifier: "formBuilder.deleteConfirm", onConfirm: { question, _ in viewModel.deleteQuestion(question.id) }
        )
    }

    private func editableRow(_ question: CustomFormQuestion, index: Int) -> some View {
        Button { viewModel.edit(question) } label: { row(question, number: index + 1) }
            .buttonStyle(.belloRow)
            .reorderActions(
                index: index, count: viewModel.draft.questions.count, move: viewModel.moveQuestions,
                rowActions: {
                    if viewModel.canDuplicate(question) {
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

    /// Said only after she tried to save a form with no question.
    private var emptyWarning: some View {
        InlineNotice(
            style: .warning, title: "formBuilder.noQuestions.title", message: "formBuilder.noQuestions.message"
        )
        .accessibilityIdentifier("formBuilder.noQuestions")
    }

    /// "Add": a native menu with the same three choices as the tiles; one that no longer fits is off.
    private var addMenu: some View {
        Menu {
            ForEach(FormItemKind.allCases, id: \.self) { item in
                Button { viewModel.add(item) } label: {
                    Label { Text(item.title) } icon: { Image(icon: item.icon) }
                }
                .disabled(!viewModel.canAdd(item))
                .accessibilityIdentifier(item.identifier)
            }
        } label: {
            // A menu's label does not take the link style: its font and color are set here, as AddLinkButton draws.
            Label { Text("formBuilder.add") } icon: { Image(icon: .plus) }
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.roseText)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                        .strokeBorder(Palette.roseDeepText, style: Self.dash)
                        .allowsHitTesting(false)
                }
        }
        .accessibilityIdentifier("formBuilder.add")
    }

    private func row(_ question: CustomFormQuestion, number: Int) -> some View {
        FormQuestionCard(
            question: question, form: viewModel.draft, number: number,
            showsIssue: viewModel.hasIssue(question: question.id), isReadOnly: viewModel.isReadOnly
        )
    }
}
