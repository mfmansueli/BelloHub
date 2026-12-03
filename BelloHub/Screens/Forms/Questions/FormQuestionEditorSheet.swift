//
//  FormQuestionEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// One question: what it asks, the answer type, the answers with the points each adds, and whether it must be
/// answered. What she writes is kept with the form's draft as she goes.
struct FormQuestionEditorSheet: View {
    let number: Int?
    let scoresPoints: Bool
    let indicators: [FormIndicator]
    let onChange: (CustomFormQuestion) -> Void
    let onSave: (CustomFormQuestion) -> Void
    /// Nil for a new question.
    let onDelete: (() -> Void)?

    @State private var question: CustomFormQuestion
    @State private var showsIssue = false
    @State private var asksDiscard = false
    @State private var showsOrder = false
    @State private var removal: RemovalRequest<CustomFormQuestion>?
    private let original: CustomFormQuestion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        edit: FormBuilderViewModel.QuestionEdit, scoresPoints: Bool, indicators: [FormIndicator],
        onChange: @escaping (CustomFormQuestion) -> Void, onSave: @escaping (CustomFormQuestion) -> Void,
        onDelete: (() -> Void)?
    ) {
        number = edit.number
        self.scoresPoints = scoresPoints
        self.indicators = indicators
        self.onChange = onChange
        self.onSave = onSave
        self.onDelete = onDelete
        _question = State(initialValue: edit.question)
        original = edit.original
    }

    private var hasChanges: Bool { CustomFormRules.cleaned(question) != CustomFormRules.cleaned(original) }
    private var problem: FormIssue.QuestionProblem? { showsIssue ? CustomFormRules.issue(of: question) : nil }
    private var title: Text {
        guard let number else { return Text("formQuestion.title.new") }
        return Text(LocalizedStringResource("formQuestion.title.edit", defaultValue: "Question \(number)"))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    text
                    kindChoice
                    answers
                    ToggleRow(
                        title: LocalizedStringResource("formQuestion.required").resolved(in: locale),
                        subtitle: LocalizedStringResource("formQuestion.required.hint").resolved(in: locale),
                        isOn: $question.isRequired, identifier: "formQuestion.required"
                    )
                    .belloCard()
                    if onDelete != nil { deleteButton }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(hasChanges)
        .onChange(of: question) { _, changed in onChange(changed) }
        .belloSheet(isPresented: $showsOrder) {
            FormOrderSheet(title: "formOrder.answers", rows: orderRows) { offsets, destination in
                question.options = question.options.movingElements(at: offsets, to: destination)
            }
        }
    }

    // MARK: - Parts

    /// The same chips as a record field's type (`FieldEditorSheet`), so the two editors read alike.
    private var kindChoice: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("formQuestion.field.kind").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            FlowLayout {
                ForEach(FormsWording.kinds) { kind in
                    Button { question = CustomFormRules.withKind(kind, question) } label: {
                        Text(spoken: FormsWording.kind(kind), locale: locale)
                    }
                    .buttonStyle(.belloChip(selected: question.kind == kind))
                    .accessibilityAddTraits(question.kind == kind ? .isSelected : [])
                    .accessibilityIdentifier("formQuestion.kind.\(kind.rawValue)")
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("formQuestion.kind")
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) { if hasChanges { asksDiscard = true } else { dismiss() } }
                .accessibilityIdentifier("formQuestion.close")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "formQuestion.discard", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            Button(role: .confirm, action: save) { Text("formBuilder.save") }
                .accessibilityIdentifier("formQuestion.save")
                .keyboardShortcut(.defaultAction)
        }
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            BelloNoteField(
                title: Text("formQuestion.field.text"), text: $question.text,
                prompt: "formQuestion.field.text.prompt", identifier: "formQuestion.textField"
            )
            if problem == .noText { issueLine(.noText) }
        }
    }

    @ViewBuilder
    private var answers: some View {
        let counts = scoresPoints && question.kind.canScore
        if question.kind.hasOptions {
            VStack(alignment: .leading, spacing: Spacing.row) {
                SectionHeader(
                    title: counts ? Text("formQuestion.section.answersValues") : Text("formQuestion.section.answers"),
                    trailing: reorder, placement: .inline
                )
                options(counts: counts)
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

    private func options(counts: Bool) -> some View {
        ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
            FormOptionCard(
                option: binding(for: option.id), number: index + 1, isYesNo: question.kind == .yesNo,
                indicators: counts ? indicators : [],
                canDelete: question.kind.hasOwnOptions && question.options.count > 2,
                onDelete: { question.options.removeAll { $0.id == option.id } }
            )
        }
    }

    /// The fixed Yes and No keep their order.
    private var reorder: SectionHeader.Trailing {
        guard question.kind.hasOwnOptions, question.options.count > 1 else { return .none }
        return .action(Text("formOrder.action"), identifier: "formQuestion.reorder") { showsOrder = true }
    }

    private var orderRows: [FormOrderSheet.Row] {
        question.options.enumerated().map { index, option in
            let number = index + 1
            let fallback = LocalizedStringResource("formQuestion.answer.prompt", defaultValue: "Answer \(number)")
            let words = option.text.trimmingCharacters(in: .whitespacesAndNewlines)
            return FormOrderSheet.Row(id: option.id, title: words.isEmpty ? fallback.resolved(in: locale) : words)
        }
    }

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
