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

    @State private var questionID: UUID?
    @State private var fieldKey: String?
    @State private var value = ""
    @State private var newField: NewRecordFieldRequest?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let failureAnchor = "failure"

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        answerSection
                        fieldSection
                        if let field = selectedField {
                            FormRememberChange(row: field, value: $value, now: nowText(field), source: sourceText)
                        }
                        if viewModel.fieldFailure != nil { failure.id(Self.failureAnchor) }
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
            .sheetPrimaryAction(
                confirmTitle, identifier: "formRemember.confirm", isLoading: viewModel.isSaving,
                isEnabled: canConfirm, action: confirm
            )
            .background(Palette.bg)
            .navigationTitle(Text("formRemember.title"))
            .navigationSubtitle(Text(LocalizedStringResource("formRemember.about", defaultValue: "About \(firstName)")))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("formRemember.close")
                        .keyboardShortcut(.cancelAction)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onAppear(perform: start)
        .onDisappear { viewModel.dismissFieldFailure() }
        .onChange(of: value) { viewModel.dismissFieldFailure() }
        .newRecordField($newField) { field in choose(field.key) }
    }

    // MARK: - Answer

    private var answerSection: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: "formRemember.answer", placement: .inline)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(verbatim: answerWords).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(verbatim: questionText).font(Typography.meta).foregroundStyle(Palette.ink2)
                if viewModel.answeredQuestions.count > 1 { changeAnswer }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard()
        }
    }

    private var changeAnswer: some View {
        Menu {
            Picker(selection: $questionID) {
                ForEach(viewModel.answeredQuestions) { question in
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
        // "Change" alone says nothing: the question it is about follows.
        .accessibilityValue(Text(verbatim: questionText))
        .accessibilityIdentifier("formRemember.changeAnswer")
        .onChange(of: questionID) { choose(firstFitting) }
    }

    // MARK: - Field

    private var fieldSection: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: "formRemember.where", placement: .inline)
            if viewModel.fieldRows.isEmpty {
                InlineNotice(
                    style: .info, title: "formRemember.noFields.title", message: "formRemember.noFields.message"
                )
                .accessibilityIdentifier("formRemember.noFields")
                Button(action: addField) { Text("formRemember.createField") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("formRemember.newField")
            } else {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(viewModel.fieldRows) { fieldRow($0) }
                    Button(action: addField) {
                        AddRowLabel(title: "formRemember.newField").padding(.horizontal, Spacing.md)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("formRemember.newField")
                }
            }
        }
    }

    @ViewBuilder
    private func fieldRow(_ row: ClientFieldRows.Row) -> some View {
        if fit(row)?.value != nil {
            Button { choose(row.key) } label: { fieldLabel(row, color: Palette.ink) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("formRemember.field.\(row.key)")
        } else {
            // Text, not a disabled button: a disabled button fades the reason, which she needs to read.
            fieldLabel(row, color: Palette.ink2)
                .accessibilityIdentifier("formRemember.field.\(row.key)")
        }
    }

    private func fieldLabel(_ row: ClientFieldRows.Row, color: Color) -> some View {
        ListRowContent(
            title: Text(verbatim: row.name), titleColor: color, accessories: row.key == fieldKey ? [.check] : []
        ) {
            EmptyView()
        } details: {
            Text((row.setting?.kind ?? row.entry?.kind ?? .text).title)
            if let reason = reason(row) { Text(verbatim: reason).foregroundStyle(Palette.amberText) }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: Spacing.gloveTarget)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(row.key == fieldKey ? .isSelected : [])
    }

    // MARK: - Failure

    @ViewBuilder
    private var failure: some View {
        switch viewModel.fieldFailure {
        case .notSaved?:
            InlineNotice(
                style: .warning, title: Text("formRemember.error.title"),
                message: Text(LocalizedStringResource(
                    "formRemember.error.message",
                    defaultValue: "Nothing changed in About \(firstName). Your choice is still here."
                ))
            )
            .accessibilityIdentifier("formRemember.error")
        case .changedMeanwhile?:
            InlineNotice(style: .warning, title: "formRemember.changed.title", message: "formRemember.changed.message")
                .accessibilityIdentifier("formRemember.changed")
        case nil:
            EmptyView()
        }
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
        return LocalizedStringResource(
            "formRemember.source", defaultValue: "Where it came from: \(title) · \(when)"
        ).resolved(in: locale)
    }

    /// Why the field does not take this answer.
    private func reason(_ row: ClientFieldRows.Row) -> String? {
        switch fit(row) {
        case .onlyOptions(let options):
            let list = options.formatted(.list(type: .or).locale(locale))
            return LocalizedStringResource("formRemember.onlyOptions", defaultValue: "It only takes \(list).")
                .resolved(in: locale)
        case .onlyNumber:
            return LocalizedStringResource("formRemember.onlyNumber").resolved(in: locale)
        case .onlyYesNo:
            return LocalizedStringResource("formRemember.onlyYesNo").resolved(in: locale)
        case .fits, nil:
            return nil
        }
    }

    private var confirmTitle: Text {
        viewModel.fieldFailure == .notSaved ? Text("formSend.tryAgain") : Text("formRemember.title")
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

    /// The first answer, and the first field that takes it.
    private func start() {
        guard questionID == nil else { return }
        questionID = viewModel.answeredQuestions.first?.id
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
            if await viewModel.updateField(field, value: value) {
                dismiss()
            } else if viewModel.fieldFailure == .changedMeanwhile {
                value = selectedField.flatMap { fit($0)?.value } ?? value
            }
        }
    }
}
