//
//  FormResponseReviewContentView.swift
//  BelloHub
//

import SwiftUI

/// An answer, in the order she reads it: the result, where it came from and what changed, every answer, her note, and
/// what she wants to remember always. Finishing marks it reviewed; nothing is sent to the client.
struct FormResponseReviewContentView: View {
    @State private var viewModel: FormResponseReviewViewModel
    @State private var sheet: FormReviewSheet?
    @State private var asksDiscard = false
    /// The form whose points she is setting up.
    @State private var edited: CustomForm?
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.dismiss) private var dismiss
    /// "See in About", with the key of the field she kept.
    private let onSeeAbout: ((String) -> Void)?

    init(viewModel: @autoclosure () -> FormResponseReviewViewModel, onSeeAbout: ((String) -> Void)? = nil) {
        _viewModel = State(initialValue: viewModel())
        self.onSeeAbout = onSeeAbout
    }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("formReview.title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(viewModel.hasUnsavedNote)
            // As drawn (6A): one answer and its button, with no tabs.
            .toolbarVisibility(.hidden, for: .tabBar)
            // Also opened inside the send sheet, where a swipe down would drop the note.
            .interactiveDismissDisabled(viewModel.hasUnsavedNote)
            .toolbar { toolbar }
            .task { await viewModel.loadAsync() }
            .belloSheet(item: $sheet) { sheet in sheetContent(sheet) }
            .belloSheet(item: $edited) { form in
                NavigationStack { FormBuilderView(draft: form, startsAtPoints: true) }
                    .presentationDetents([.large])
            }
            .alert(Text("formReview.error.saveTitle"), isPresented: saveFailed) {
                Button(role: .cancel) {} label: { Text("common.close") }
            } message: {
                Text("formReview.error.saveMessage")
            }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        if viewModel.hasUnsavedNote {
            ToolbarItem(placement: .cancellationAction) {
                Button { asksDiscard = true } label: {
                    Label { Text("common.back") } icon: { Image(icon: .back) }
                }
                .accessibilityIdentifier("formReview.back")
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "formReview.discard", onDiscard: { dismiss() }
                )
            }
        }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let content = viewModel.content(words: words), let response = viewModel.response,
           let form = viewModel.form {
            ScrollView {
                StaggeredStack(spacing: 0) {
                    FormReviewHeader(
                        clientName: viewModel.client?.name ?? "", response: response, form: form, formatters: formatters
                    )
                    FormReviewResults(content: content, gap: viewModel.comparisonGap, firstName: firstName) {
                        sheet = $0
                    }
                    if let form = viewModel.formWithoutPoints {
                        FormPointsOfferLine { edited = form }.padding(.top, Spacing.row)
                    }
                    SectionHeader(title: "formReview.answers.title")
                    FormAnswersCard(rows: content.answers)
                    if let kept = viewModel.remembered { rememberedNotice(kept).padding(.top, Spacing.lg) }
                    note
                    remember
                    FooterNote(text: "formReview.onlyYou", icon: .lock).padding(.top, Spacing.md)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.bottom, Spacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
            .accessibilityIdentifier("formReview.scroll")
            .sheetPrimaryAction(
                Text(viewModel.isNew ? "formReview.finish" : "formReview.saveNote"),
                identifier: "formReview.finish", isLoading: viewModel.isSaving,
                note: viewModel.noteSaved ? noteSaved : nil, style: viewModel.isNew ? .belloPrimary : .belloSecondary,
                action: viewModel.finish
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

    private var note: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "formReview.note.title")
            BelloNoteField(
                title: Text("formReview.note.title"), text: $viewModel.note, prompt: "formReview.note.prompt",
                showsTitle: false, isSensitive: true, identifier: "formReview.note"
            )
        }
    }

    private var noteSaved: SheetPrimaryBar.Note {
        SheetPrimaryBar.Note(
            text: Text("formReview.toast.noteSaved"), identifier: "formReview.noteSaved", isDone: true
        )
    }

    /// "Always remember": one answer kept in the client's fields, optional, one at a time.
    private var remember: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if viewModel.remembered != nil {
                AddLinkButton(title: "formRemember.another", identifier: "formReview.remember") { sheet = .remember }
            } else {
                rememberCard
            }
        }
        .padding(.top, Spacing.lg)
    }

    private var rememberCard: some View {
        ListCard {
            Button { sheet = .remember } label: {
                ListRowContent(title: rememberTitle, accessories: [.chevron]) {
                    IconTile(icon: .user, tint: .neutral)
                } details: {
                    Text(spoken: rememberDetail, locale: locale)
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.row)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.belloRow)
            .disabled(viewModel.answeredQuestions.isEmpty)
            .accessibilityIdentifier("formReview.remember")
        }
    }

    private var rememberTitle: Text {
        viewModel.fieldUpdates.isEmpty ? Text("formRemember.title") : Text("formRemember.another")
    }

    private var rememberDetail: String {
        LocalizedStringResource(
            "formRemember.detail", defaultValue: "Keeps an answer in About \(firstName). Optional."
        ).resolved(in: locale)
    }

    private func rememberedNotice(_ entry: RecordFieldEntry) -> some View {
        let value = RecordEntryText.text(entry, formatters: formatters, locale: locale)
        let field = entry.name
        return InlineNotice(
            style: .done,
            title: Text(LocalizedStringResource(
                "formRemember.kept.title", defaultValue: "It's now in About \(firstName)"
            )),
            message: Text(LocalizedStringResource(
                "formRemember.kept.message",
                defaultValue: "\(BidiIsolate.wrap(field)): \(BidiIsolate.wrap(value))"
            )),
            icon: .check,
            action: onSeeAbout.map { open in
                InlineNotice.Action(
                    title: Text(LocalizedStringResource(
                        "formRemember.kept.see", defaultValue: "See in About \(firstName)"
                    )),
                    identifier: "formReview.seeAbout", perform: { open(entry.key) }
                )
            }
        )
        .accessibilityIdentifier("formReview.remembered.\(entry.key)")
    }

    // MARK: - Sheets

    @ViewBuilder
    private func sheetContent(_ sheet: FormReviewSheet) -> some View {
        switch sheet {
        case .points:
            if let content = viewModel.content(words: words) {
                FormPointsSheet(results: content.results)
            }
        case .comparison:
            if let comparison = viewModel.content(words: words)?.comparison {
                FormCompareSheet(
                    comparison: comparison, showsIndicatorNames: comparison.indicators.count > 1, formatters: formatters
                )
            }
        case .remember:
            FormRememberSheet(viewModel: viewModel, words: words, formatters: formatters)
        }
    }

    // MARK: - Helpers

    private var firstName: String { BidiIsolate.wrap(viewModel.client?.firstName ?? "") }

    private var words: FormReviewContent.Words { FormsWording.reviewWords(locale: locale) }

    private var formatters: Formatters {
        .forms(profile: profile, locale: locale)
    }

    private var saveFailed: Binding<Bool> {
        Binding(get: { viewModel.saveFailed }, set: { if !$0 { viewModel.dismissSaveFailure() } })
    }
}
