//
//  FormQuestionEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// One question of her form (FORMS-A), in the kit's sheet (D126): ✕ and "Question 2" at the top, the question, the
/// answer type, Required, the answers (with a value per indicator when the form adds up points), Delete, and one
/// "Save question" at the bottom. Changing the type keeps what still fits (CustomFormRules.withKind). Nothing reaches
/// the form until she saves the question, and the form is stored only when she saves the form.
struct FormQuestionEditorSheet: View {
    let number: Int?
    let scoresPoints: Bool
    let indicators: [FormIndicator]
    let onSave: (CustomFormQuestion) -> Void
    /// Nil for a new question.
    let onDelete: (() -> Void)?

    @State private var question: CustomFormQuestion
    @State private var showsIssue = false
    @State private var asksDiscard = false
    @State private var removal: RemovalRequest<CustomFormQuestion>?
    private let original: CustomFormQuestion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        question: CustomFormQuestion, number: Int?, scoresPoints: Bool, indicators: [FormIndicator],
        onSave: @escaping (CustomFormQuestion) -> Void, onDelete: (() -> Void)?
    ) {
        self.number = number
        self.scoresPoints = scoresPoints
        self.indicators = indicators
        self.onSave = onSave
        self.onDelete = onDelete
        _question = State(initialValue: question)
        original = question
    }

    private var hasChanges: Bool { CustomFormRules.cleaned(question) != CustomFormRules.cleaned(original) }
    private var problem: FormIssue.QuestionProblem? { showsIssue ? CustomFormRules.issue(of: question) : nil }
    private var title: Text {
        guard let number else { return Text("formQuestion.title.new") }
        return Text(LocalizedStringResource("formQuestion.title.edit", defaultValue: "Question \(number)"))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    BelloNoteField(
                        title: Text("formQuestion.field.text"), text: $question.text,
                        prompt: "formQuestion.field.text.prompt", identifier: "formQuestion.textField"
                    )
                    if problem == .noText { issueLine(.noText) }
                }
                SegmentedChoiceRow(
                    title: LocalizedStringResource("formQuestion.field.kind"),
                    selection: Binding(
                        get: { question.kind }, set: { question = CustomFormRules.withKind($0, question) }
                    ),
                    options: FormsWording.kinds, label: { FormsWording.kind($0).resolved(in: locale) },
                    identifier: "formQuestion.kind"
                )
                ToggleRow(
                    title: LocalizedStringResource("formQuestion.required").resolved(in: locale),
                    subtitle: LocalizedStringResource("formQuestion.required.hint").resolved(in: locale),
                    isOn: $question.isRequired, identifier: "formQuestion.required"
                )
                .belloCard()
                answers
                if onDelete != nil { deleteButton }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) { header }
        .sheetPrimaryAction(Text("formQuestion.save"), identifier: "formQuestion.save", action: save)
        .background(Palette.bg)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(hasChanges)
        .accessibilityIdentifier("formQuestion.sheet")
    }

    // MARK: - Parts

    private var header: some View {
        SheetHeader(
            titleText: title, closeLabel: "common.close", closeIdentifier: "formQuestion.close",
            closeQuestion: DiscardChangesDialog(
                isPresented: $asksDiscard, identifier: "formQuestion.discard", onDiscard: { dismiss() }
            ),
            onClose: { if hasChanges { asksDiscard = true } else { dismiss() } }
        )
        .padding(.bottom, Spacing.sm)
        .background(Palette.bg)
    }

    @ViewBuilder
    private var answers: some View {
        let counts = scoresPoints && question.kind.canScore
        if question.kind.hasOptions {
            VStack(alignment: .leading, spacing: Spacing.row) {
                Text(counts ? answersValuesTitle : answersTitle)
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
                    FormOptionCard(
                        option: binding(for: option.id), number: index + 1, isYesNo: question.kind == .yesNo,
                        indicators: counts ? indicators : [],
                        canDelete: question.kind.hasOwnOptions && question.options.count > 2,
                        onDelete: { question.options.removeAll { $0.id == option.id } }
                    )
                }
                if let problem, problem != .noText { issueLine(problem) }
                if question.kind.hasOwnOptions, question.options.count < CustomFormRules.maxOptions {
                    Button { question.options.append(FormOption(text: "")) } label: {
                        AddRowLabel(title: "formQuestion.addAnswer")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("formQuestion.addAnswer")
                }
                if counts {
                    hint("formQuestion.values.hint")
                } else if question.kind == .yesNo {
                    hint("formQuestion.yesNo.hint")
                }
            }
        } else if scoresPoints {
            hint("formQuestion.values.noPoints")
        }
    }

    /// Keys, not Strings: a ternary of literals would be a String and show the key itself.
    private var answersTitle: LocalizedStringKey { "formQuestion.section.answers" }
    private var answersValuesTitle: LocalizedStringKey { "formQuestion.section.answersValues" }

    private var deleteButton: some View {
        Button { removal = .delete(original) } label: { Text("formQuestion.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("formQuestion.delete")
            .removalDialog(
                $removal, title: { _, _ in Text("formQuestion.delete.confirm") },
                identifier: "formQuestion.deleteConfirm",
                onConfirm: { _, _ in
                    onDelete?()
                    dismiss()
                }
            )
    }

    private func hint(_ key: LocalizedStringKey) -> some View {
        Text(key)
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func issueLine(_ problem: FormIssue.QuestionProblem) -> some View {
        Text(FormsWording.issue(problem))
            .font(Typography.footnote)
            .foregroundStyle(Palette.coralText)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("formQuestion.issue")
    }

    private func binding(for id: UUID) -> Binding<FormOption> {
        Binding {
            question.option(id) ?? FormOption(id: id, text: "")
        } set: { updated in
            guard let index = question.options.firstIndex(where: { $0.id == id }) else { return }
            question.options[index] = updated
        }
    }

    // MARK: - Actions

    private func save() {
        guard CustomFormRules.issue(of: question) == nil else {
            showsIssue = true
            return
        }
        onSave(CustomFormRules.cleaned(question))
        dismiss()
    }
}
