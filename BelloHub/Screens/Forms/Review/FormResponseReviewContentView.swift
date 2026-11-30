//
//  FormResponseReviewContentView.swift
//  BelloHub
//

import SwiftUI

/// One answer, as the approved prototype's "Resposta" (FORMS-C, D133): who answered and when, the form's title, "To
/// review" or "Reviewed" and the version it was kept as; the result by **her** rules (only she sees it); the
/// comparison with the client's previous compatible answer; every question with its answer; her note; and the
/// decision: keep it in the history only, or update a record field (before → after, confirmed). One primary action at
/// the bottom: "Finish review", or "Save note" once reviewed. Wording is hers and neutral: no verdict, no advice.
struct FormResponseReviewContentView: View {
    @State private var viewModel: FormResponseReviewViewModel
    @State private var updatingField = false
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss

    init(viewModel: @autoclosure () -> FormResponseReviewViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("formReview.title"))
            .navigationBarTitleDisplayMode(.inline)
            .task { await viewModel.loadAsync() }
            .onChange(of: viewModel.didFinish) { _, finished in if finished { dismiss() } }
            .belloSheet(isPresented: $updatingField) {
                FormFieldUpdateSheet(
                    rows: viewModel.fieldRows, source: sourceLines, isSaving: viewModel.isSaving,
                    onSave: { row, value in await viewModel.updateField(row, value: value) },
                    onClose: { updatingField = false }
                )
            }
            .alert(Text("formReview.error.saveTitle"), isPresented: saveFailed) {
                Button(role: .cancel) {} label: { Text("common.close") }
            } message: {
                Text("formReview.error.saveMessage")
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let content = viewModel.content(words: words), let response = viewModel.response,
           let form = viewModel.form {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header(response, form: form)
                    if !content.results.isEmpty { results(content) }
                    if let comparison = content.comparison {
                        SectionHeader(title: "formReview.compare.title")
                        FormComparisonCard(
                            comparison: comparison, showsIndicatorNames: content.showsIndicatorNames,
                            formatters: formatters
                        )
                    }
                    SectionHeader(title: "formReview.answers.title")
                    FormAnswersCard(rows: content.answers)
                    note
                    decision
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.bottom, Spacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
            .sheetPrimaryAction(
                Text(viewModel.isNew ? "formReview.finish" : "formReview.saveNote"),
                identifier: "formReview.finish", isLoading: viewModel.isSaving, action: viewModel.finish
            )
        } else if let message = viewModel.errorMessage {
            ErrorNotice(message: message, actionTitle: "clientProfile.error.retry", action: viewModel.load)
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityIdentifier("formReview.error")
        } else {
            VStack(spacing: Spacing.md) {
                Skeleton(height: 120, cornerRadius: Radius.card)
                Skeleton(height: 220, cornerRadius: Radius.card)
            }
            .padding(Spacing.gutter)
            .frame(maxHeight: .infinity, alignment: .top)
            .accessibilityIdentifier("formReview.loading")
        }
    }

    // MARK: - Sections

    private func header(_ response: FormResponse, form: CustomForm) -> some View {
        let name = viewModel.client?.name ?? ""
        let day = formatters.recentDate(response.submittedAt, now: Date())
        let when = "\(day), \(formatters.time(response.submittedAt))"
        let version = response.version
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(LocalizedStringResource(
                "formReview.answeredBy", defaultValue: "\(BidiIsolate.wrap(name)) · answered \(when)"
            ))
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            Text(verbatim: form.title)
                .font(Typography.title)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: Spacing.xs) {
                if response.isNew {
                    StatusChip(label: "clientRecord.timeline.toReview", style: StatusPalette.attention)
                } else {
                    StatusChip(label: "clientRecord.timeline.reviewed", style: StatusPalette.completed)
                }
                StatusChip(
                    text: Text(LocalizedStringResource(
                        "clientRecord.timeline.version", defaultValue: "Version \(version)"
                    )),
                    style: StatusPalette.place
                )
            }
            Text(LocalizedStringResource(
                "formReview.keptAs", defaultValue: "Saved with the questions of version \(version)."
            ))
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.header")
    }

    private func results(_ content: FormReviewContent) -> some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: content.results.count > 1 ? "formReview.results.title" : "formReview.result.title")
            FooterNote(text: "formReview.result.private", icon: .lock)
            ForEach(content.results) { result in
                FormResultCard(result: result, showsName: content.showsIndicatorNames)
            }
        }
    }

    private var note: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "formReview.note.title")
            BelloNoteField(
                title: Text("formReview.note.title"), text: $viewModel.note, prompt: "formReview.note.prompt",
                showsTitle: false, isSensitive: true, identifier: "formReview.note"
            )
        }
    }

    private var decision: some View {
        let firstName = viewModel.client?.firstName ?? ""
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "formReview.decision.title")
            ChoiceCard(
                title: Text(FormReviewDecision.historyOnly.title),
                subtitle: Text(LocalizedStringResource(
                    "formReview.decision.history.detail",
                    defaultValue: """
                        The answer stays in \(BidiIsolate.wrap(firstName))'s history. The record doesn't change.
                        """
                )),
                isSelected: viewModel.decision == .historyOnly, identifier: "formReview.decision.historyOnly"
            ) { viewModel.decision = .historyOnly }
            ChoiceCard(
                title: Text(FormReviewDecision.updateField.title),
                subtitle: Text("formReview.decision.update.detail"),
                isSelected: viewModel.decision == .updateField, identifier: "formReview.decision.updateField"
            ) { viewModel.decision = .updateField }
            if viewModel.decision == .updateField {
                Button { updatingField = true } label: { Text("formReview.decision.choose") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("formReview.chooseField")
            }
            ForEach(Array(viewModel.fieldUpdates.enumerated()), id: \.offset) { _, update in
                updatedNotice(update)
            }
        }
    }

    private func updatedNotice(_ update: FormFieldUpdate) -> some View {
        let field = update.after.name
        let old = update.before.map { RecordEntryText.text($0, formatters: formatters, locale: locale) }
            ?? LocalizedStringResource("beforeAfter.empty").resolved(in: locale)
        let new = RecordEntryText.text(update.after, formatters: formatters, locale: locale)
        return InlineNotice(
            style: .info,
            title: Text(LocalizedStringResource("formReview.updated.title", defaultValue: "\(field) updated")),
            message: Text(LocalizedStringResource(
                "formReview.updated.message",
                defaultValue: """
                    From “\(BidiIsolate.wrap(old))” to “\(BidiIsolate.wrap(new))”. \
                    The record keeps the change and where it came from.
                    """
            ))
        )
        .accessibilityIdentifier("formReview.updated.\(update.key)")
    }

    // MARK: - Helpers

    /// The questions and answers the field update shows under "Where it came from".
    private var sourceLines: [FormReviewContent.AnswerRow] {
        viewModel.content(words: words)?.answers.filter { $0.answer != nil } ?? []
    }

    private var words: FormReviewContent.Words {
        let locale = locale
        return FormReviewContent.Words(
            option: { FormsWording.optionText(id: $0, text: $1, locale: locale) },
            number: { $0.formatted(.number.locale(locale)) },
            rangeName: { FormsWording.rangeName($0, at: $1, locale: locale) }
        )
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: "USD")
    }

    private var saveFailed: Binding<Bool> {
        Binding(get: { viewModel.saveFailed }, set: { if !$0 { viewModel.dismissSaveFailure() } })
    }
}
