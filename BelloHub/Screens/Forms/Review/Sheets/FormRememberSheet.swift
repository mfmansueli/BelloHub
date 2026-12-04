//
//  FormRememberSheet.swift
//  BelloHub
//

import SwiftUI

/// "Always remember": which answer, which of her fields, and what the field will say. A field whose type does not take
/// the answer is dimmed with the reason; with no field yet she makes one here and comes back. Nothing changes before
/// the button, and the field and its trail are written together or not at all.
struct FormRememberSheet: View {
    let viewModel: FormResponseReviewViewModel
    let words: FormReviewContent.Words
    let formatters: Formatters
    /// The answer she asked to keep; nil is the first one.
    var startsAt: UUID?

    @State private var questionID: UUID?
    @State private var fieldKey: String?
    @State private var value = ""
    @State private var newField: NewRecordFieldRequest?
    @State private var showsSource = false
    /// What she asked for while words she typed were not saved.
    @State private var pending: FormRememberStep?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let failureAnchor = "failure"

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        answerSection
                        fieldSection
                        if let field = selectedField {
                            FormRememberChange(
                                row: field, value: $value, now: nowText(field), source: sourceText
                            ) { showsSource = true }
                        }
                        if let failure = viewModel.fieldFailure {
                            FormRememberFailureNotice(failure: failure, firstName: firstName).id(Self.failureAnchor)
                        }
                    }
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.vertical, Spacing.md)
                }
                .scrollDismissesKeyboard(.interactively)
                .accessibilityIdentifier("formRemember.scroll")
                // The notice is the last thing of a long sheet: without this she would only see "Try again".
                .onChange(of: viewModel.fieldFailure) { _, problem in
                    guard problem != nil else { return }
                    withAnimation(reduceMotion ? nil : Motion.ease()) {
                        proxy.scrollTo(Self.failureAnchor, anchor: .bottom)
                    }
                }
            }
            .safeAreaInset(edge: .bottom) { bar }
            .onClientMist(viewModel.client?.id)
            .navigationTitle(Text("formRemember.title"))
            .navigationSubtitle(Text(LocalizedStringResource("formRemember.about", defaultValue: "About \(firstName)")))
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $showsSource) { source }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { ask(.close) }
                        .accessibilityIdentifier("formRemember.close")
                        .keyboardShortcut(.cancelAction)
                        .modifier(discard(.close))
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(hasTyped || viewModel.isSaving)
        .onAppear(perform: start)
        .onDisappear { viewModel.dismissFieldFailure() }
        .onChange(of: value) { viewModel.dismissFieldFailure() }
        .newRecordField($newField) { field in choose(field.key) }
    }

    /// The answer itself, read only, to check before keeping.
    @ViewBuilder
    private var source: some View {
        if let content = viewModel.content(words: words), let response = viewModel.response, let form = viewModel.form {
            FormRememberSourceView(
                content: content, response: response, form: form, clientName: viewModel.client?.name ?? "",
                formatters: formatters
            )
        }
    }

    // MARK: - Answer

    private var answerSection: some View {
        FormRememberAnswerSection(
            questionID: Binding(get: { questionID }, set: { if let id = $0, id != questionID { ask(.answer(id)) } }),
            questions: viewModel.answeredQuestions, answer: answerWords, question: questionText
        )
        .modifier(discard(pending?.isAnswer == true ? pending : nil))
    }

    // MARK: - Field

    private var fieldSection: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: "formRemember.where", placement: .inline)
            if viewModel.fieldRows.isEmpty {
                InlineNotice(
                    style: .info, title: "formRemember.noFields.title", message: "formRemember.noFields.message",
                    icon: .note
                )
                .accessibilityIdentifier("formRemember.noFields")
                Button { ask(.newField) } label: {
                    Label { Text("formRemember.createField") } icon: { Image(icon: .plus) }
                }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("formRemember.newField")
            } else {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(viewModel.fieldRows) { fieldRow($0) }
                    Button { ask(.newField) } label: {
                        AddRowLabel(title: "formRemember.newField").padding(.horizontal, Spacing.md)
                    }
                    .buttonStyle(.belloRow)
                    .modifier(discard(.newField))
                    .accessibilityIdentifier("formRemember.newField")
                }
                .environment(\.isOnMist, false)
            }
        }
    }

    @ViewBuilder
    private func fieldRow(_ row: ClientFieldRows.Row) -> some View {
        if fit(row)?.value != nil {
            Button { ask(.field(row.key)) } label: { fieldLabel(row) }
                .buttonStyle(.belloRow)
                .modifier(discard(.field(row.key)))
                .accessibilityIdentifier("formRemember.field.\(row.key)")
        } else {
            // Text, not a disabled button: a disabled button fades the reason, which she needs to read.
            fieldLabel(row)
                .accessibilityIdentifier("formRemember.field.\(row.key)")
        }
    }

    private func fieldLabel(_ row: ClientFieldRows.Row) -> FormRememberFieldLabel {
        FormRememberFieldLabel(row: row, fit: fit(row), isOn: row.key == fieldKey)
    }

    // MARK: - Words

    private var firstName: String { BidiIsolate.wrap(viewModel.client?.firstName ?? "") }

    private var question: CustomFormQuestion? {
        viewModel.answeredQuestions.first { $0.id == questionID }
    }

    private var answerWords: String {
        guard let question else { return "" }
        return FormReviewContent.answerText(viewModel.answer(to: question.id), question: question, words: words) ?? ""
    }

    private var questionText: String {
        guard let question, let form = viewModel.form,
              let index = form.questions.firstIndex(where: { $0.id == question.id }) else { return "" }
        let number = index + 1
        let text = question.text
        return LocalizedStringResource("formReview.answers.question", defaultValue: "\(number). \(text)")
            .resolved(in: locale)
    }

    private func nowText(_ row: ClientFieldRows.Row) -> String {
        row.entry.map { RecordEntryText.text($0, formatters: formatters, locale: locale) }
            ?? LocalizedStringResource("beforeAfter.empty").resolved(in: locale)
    }

    private var sourceText: String {
        guard let response = viewModel.response, let form = viewModel.form else { return "" }
        let title = BidiIsolate.wrap(form.title)
        let when = formatters.recentMoment(response.submittedAt, now: Date(), midSentence: true)
        return "\(title) · \(when)"
    }

    private var confirmTitle: Text {
        viewModel.fieldFailure == .notSaved ? Text("formSend.tryAgain") : Text("formRemember.title")
    }

    /// The one action, in the bar of every step of the path; why it is off is said over it.
    private var bar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                if !canConfirm, selectedField?.entry != nil, !hasTyped {
                    Text("formRemember.unchanged")
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("formRemember.unchanged")
                }
                Button(action: confirm) { confirmTitle }
                    .buttonStyle(.belloPrimary)
                    .buttonLoading(viewModel.isSaving)
                    .disabled(!canConfirm && !viewModel.isSaving)
                    .accessibilityIdentifier("formRemember.confirm")
            }
        }
    }

    // MARK: - Choosing

    private var selectedField: ClientFieldRows.Row? {
        viewModel.fieldRows.first { $0.key == fieldKey }
    }

    private var canConfirm: Bool {
        guard let field = selectedField else { return false }
        let new = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return !new.isEmpty && new != field.entry?.value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var firstFitting: String? {
        viewModel.fieldRows.first { fit($0)?.value != nil }?.key
    }

    private func fit(_ row: ClientFieldRows.Row) -> FormFieldFit? {
        guard let question, let answer = viewModel.answer(to: question.id) else { return nil }
        return FormFieldFit.make(answer: answer, words: answerWords, field: row, locale: locale)
    }

    /// What the chosen field would say with the answer as it is: anything else is hers.
    private var hasTyped: Bool {
        guard let field = selectedField else { return false }
        return value.trimmingCharacters(in: .whitespacesAndNewlines) != (fit(field)?.value ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Does `step`, or asks first when words she typed would be lost.
    private func ask(_ step: FormRememberStep) {
        guard step != .field(fieldKey ?? "") else { return }
        if hasTyped { pending = step } else { perform(step) }
    }

    private func perform(_ step: FormRememberStep) {
        switch step {
        case .close:
            dismiss()
        case .field(let key):
            choose(key)
        case .answer(let id):
            questionID = id
            choose(firstFitting)
        case .newField:
            addField()
        }
    }

    /// The question on the control that asked for `step`.
    private func discard(_ step: FormRememberStep?) -> DiscardChangesDialog {
        DiscardChangesDialog(
            isPresented: Binding(
                get: { step != nil && pending == step }, set: { if !$0, pending == step { pending = nil } }
            ),
            identifier: "formRemember.discard", onDiscard: { if let step { perform(step) } }
        )
    }

    /// The first answer, and the first field that takes it.
    private func start() {
        guard questionID == nil else { return }
        questionID = startsAt ?? viewModel.answeredQuestions.first?.id
        choose(firstFitting)
    }

    /// The one new-field sheet, filled from the question she is keeping; it comes back with the field chosen.
    private func addField() {
        guard let question else { return }
        let draft = FormFieldDraft.make(question: question) {
            FormsWording.optionText(id: $0.id, text: $0.text, locale: locale)
        }
        var lines = [String]()
        if draft.kind.hasOptions {
            lines.append(LocalizedStringResource("formRemember.newField.fromQuestion").resolved(in: locale))
        }
        lines.append(LocalizedStringResource(
            "formRemember.newField.comesBack", defaultValue: "After you add it, you go back to \(firstName)'s answer."
        ).resolved(in: locale))
        newField = NewRecordFieldRequest(place: .client, draft: draft, note: lines.joined(separator: "\n"))
    }

    private func choose(_ key: String?) {
        fieldKey = key
        value = selectedField.flatMap { fit($0)?.value } ?? ""
    }

    private func confirm() {
        guard let field = selectedField else { return }
        Task {
            if await viewModel.updateField(field, value: value, questionID: questionID) {
                dismiss()
            } else if viewModel.fieldFailure == .changedMeanwhile {
                value = selectedField.flatMap { fit($0)?.value } ?? value
            }
        }
    }
}
