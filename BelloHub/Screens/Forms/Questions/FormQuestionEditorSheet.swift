//
//  FormQuestionEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// One question, as the canvas draws it (FO-07): what it asks as a big serif title edited in place, then one card with
/// how it is answered (a native menu) and whether it must be answered, then the answers with the points each adds, all
/// on the first screen. What she writes is kept with the form's draft as she goes. A native `List`, for dragging the
/// answers by their handle and swiping one away; named actions have the same steps without a drag.
struct FormQuestionEditorSheet: View {
    let number: Int?
    let scoresPoints: Bool
    let indicators: [FormIndicator]
    let onChange: (CustomFormQuestion) -> Void
    let onSave: (CustomFormQuestion) -> Void
    /// Nil for a new question.
    let onDelete: (() -> Void)?
    /// "Next question" (D188, B4): keeps this one and opens a new blank one; nil when the form has no room.
    let onNext: ((CustomFormQuestion) -> Void)?

    @State private var question: CustomFormQuestion
    @State private var showsIssue = false
    @State private var asksDiscard = false
    @State private var removal: RemovalRequest<CustomFormQuestion>?
    private let original: CustomFormQuestion
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        edit: FormBuilderViewModel.QuestionEdit, scoresPoints: Bool, indicators: [FormIndicator],
        onChange: @escaping (CustomFormQuestion) -> Void, onSave: @escaping (CustomFormQuestion) -> Void,
        onDelete: (() -> Void)?, onNext: ((CustomFormQuestion) -> Void)? = nil
    ) {
        number = edit.number
        self.onNext = onNext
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
        guard choosesKind else { return Text(FormItemKind(question.kind).title) }
        guard let number else { return Text("formQuestion.title.new") }
        return Text(LocalizedStringResource("formQuestion.title.edit", defaultValue: "Question \(number)"))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    text
                        .listRowBackground(Color.clear)
                        .listRowInsets(Self.clearInsets)
                }
                if choosesKind {
                    Section {
                        kindChoice
                        required
                    }
                }
                answers
                Section {
                    FormQuestionClientPreview(question: question)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                } header: {
                    FieldHeader("formQuestion.preview.title")
                        .textCase(nil)
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
                }
                if onNext != nil {
                    Section {
                        nextButton
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets())
                    }
                }
                if onDelete != nil {
                    Section {
                        deleteButton
                            .listRowBackground(Color.clear)
                            .listRowInsets(Self.clearInsets)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(Spacing.sm)
            .contentMargins(.top, 0, for: .scrollContent)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .onClientMist(nil)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(hasChanges)
        .onChange(of: question) { _, changed in onChange(changed) }
    }

    // MARK: - Parts

    /// The list rounds the corners of every section, also with no card behind it: a label at the very edge lost its
    /// first letter.
    private static let clearInsets = EdgeInsets(top: Spacing.lg, leading: 0, bottom: Spacing.lg, trailing: 0)

    /// How it is answered: one row with the chosen type that opens the system menu of the five (canvas FO-07). The
    /// whole list of types on the page pushed the answers off the first screen.
    private var kindChoice: some View {
        MenuRow(
            title: "formQuestion.howAnswered", selection: kind,
            value: FormsWording.kind(question.kind).resolved(in: locale), minHeight: 52
        ) {
            ForEach(FormsWording.kinds, id: \.self) { kind in
                Text(FormsWording.kind(kind)).tag(kind)
            }
        }
        .padding(.horizontal, Spacing.md)
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
        .accessibilityIdentifier("formQuestion.kind")
    }

    /// Always one answer type: choosing the one it has changes nothing.
    private var kind: Binding<FormQuestionKind> {
        Binding {
            question.kind
        } set: { kind in
            guard kind != question.kind else { return }
            question = CustomFormRules.withKind(kind, question)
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
            ToolbarConfirmButton(title: Text("formBuilder.save"), action: save)
                .accessibilityIdentifier("formQuestion.save")
        }
    }

    /// What it asks, as the client will read it: a serif title edited where it stands. VoiceOver reads "Question";
    /// a missing text is said under it.
    private var text: some View {
        InlineTitleField(
            text: $question.text, label: Text("formQuestion.field.text"),
            prompt: Text("formQuestion.field.text.prompt"),
            errorMessage: problem == .noText ? Text(FormsWording.issue(.noText)) : nil,
            identifier: "formQuestion.textField"
        )
    }

    private var counts: Bool { scoresPoints && question.kind.canScore }

    @ViewBuilder
    private var answers: some View {
        if question.kind.hasOptions {
            Section {
                options
            } header: {
                FieldHeader(counts ? "formQuestion.section.answersValues" : "formQuestion.section.answers")
                .textCase(nil)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
            } footer: {
                if let problem, problem != .noText {
                    issueLine(problem)
                } else if counts {
                    hint("formQuestion.values.hint")
                } else if question.kind == .yesNo {
                    hint("formQuestion.yesNo.hint")
                }
            }
            if question.kind.hasOwnOptions, question.options.count < CustomFormRules.maxOptions { addAnswer }
        } else if scoresPoints {
            Section {} footer: { hint("formQuestion.values.noPoints") }
        }
    }

    private var options: some View {
        ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
            FormOptionRow(
                option: binding(for: option.id), number: index + 1, isYesNo: question.kind == .yesNo,
                indicators: counts ? indicators : [], isMovable: canMove
            )
            .listRowBackground(Palette.surface)
            .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.row))
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                if canDelete { delete(option) }
            }
            // A long press on a text field places the cursor: no menu, the same steps as named actions. VoiceOver gets
            // Delete from the swipe.
            .reorderActions(index: index, count: canMove ? question.options.count : 1, showsMenu: false, move: move)
        }
        .onMove(perform: dragging)
    }

    private var dragging: ((IndexSet, Int) -> Void)? {
        canMove ? { move($0, $1) } : nil
    }

    /// The fixed Yes and No keep their order.
    private var canMove: Bool { question.kind.hasOwnOptions && question.options.count > 1 }

    private var canDelete: Bool { question.kind.hasOwnOptions && question.options.count > 2 }

    private func move(_ offsets: IndexSet, _ destination: Int) {
        question.options = question.options.movingElements(at: offsets, to: destination)
    }

    private func delete(_ option: FormOption) -> some View {
        Button(role: .destructive) { question.options.removeAll { $0.id == option.id } } label: {
            Label { Text("formQuestion.answer.delete") } icon: { Image(icon: .trash) }
        }
        .tint(SwipePalette.destructive)
        .accessibilityIdentifier("formQuestion.answer.delete")
    }

    private var addAnswer: some View {
        Section {
            AddLinkButton(title: "formQuestion.addAnswer", identifier: "formQuestion.addAnswer") {
                question.options.append(FormOption(text: ""))
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
        }
    }

    /// The canvas shows the switch with its name alone; what it does stays as the VoiceOver hint.
    private var required: some View {
        ToggleRow(
            title: LocalizedStringResource("formQuestion.required").resolved(in: locale),
            isOn: $question.isRequired, identifier: "formQuestion.required"
        )
        .accessibilityHint(Text("formQuestion.required.hint"))
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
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

// MARK: - Next question

extension FormQuestionEditorSheet {
    /// Keeps this question and opens the next one blank, so she writes them all in a row.
    var nextButton: some View {
        Button(action: next) {
            Label { Text("formQuestion.next") } icon: { Image(icon: .arrowForward) }
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("formQuestion.next")
    }

    /// The same check as Save; the builder then opens the next question in this sheet's place.
    func next() {
        guard CustomFormRules.issue(of: question) == nil else {
            showsIssue = true
            return
        }
        onNext?(CustomFormRules.cleaned(question))
    }
}

// MARK: - Item kind

private extension FormQuestionEditorSheet {
    /// A section heading and a signature (D225) have only their words: no answer type, never optional to the client.
    var choosesKind: Bool { FormItemKind(question.kind) == .question }
}
