//
//  FormResponseReviewContentView.swift
//  BelloHub
//

import SwiftUI

/// An answer on one page (D163, F1), in the order she reads it: the score and what changed, every answer on a line with
/// Filter at the top, her own block of the form when it has one (D214),
/// and her note. "Always remember" stands under an answer. Opening it reviews it (P6, D231), so the bar offers the next
/// answer, or saves the note she changed; nothing is sent to the client.
struct FormResponseReviewContentView: View {
    @State private var viewModel: FormResponseReviewViewModel
    @State private var sheet: FormReviewSheet?
    @State private var shows = FormAnswerShows.all
    /// The question she tapped "Always remember" under.
    @State private var rememberedQuestionID: UUID?
    @State private var asksDiscard = false
    /// The form whose points she is setting up.
    @State private var edited: CustomForm?
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(\.dismiss) private var dismiss
    /// "See in About", with the key of the field she kept.
    private let onSeeAbout: ((String) -> Void)?
    /// Opens the next answer that waits; nil where it cannot be opened (inside a sheet).
    private let onNext: ((FormResponseReviewViewModel.Next) -> Void)?

    init(
        viewModel: @autoclosure () -> FormResponseReviewViewModel, onSeeAbout: ((String) -> Void)? = nil,
        onNext: ((FormResponseReviewViewModel.Next) -> Void)? = nil
    ) {
        _viewModel = State(initialValue: viewModel())
        self.onSeeAbout = onSeeAbout
        self.onNext = onNext
    }

    var body: some View {
        content
            .onClientMist(viewModel.clientID)
            .navigationTitle(Text("formReview.title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(viewModel.hasUnsavedChanges)
            // As drawn (6A): one answer and its button, with no tabs.
            .toolbarVisibility(.hidden, for: .tabBar)
            // Also opened inside the send sheet, where a swipe down would drop the note.
            .interactiveDismissDisabled(viewModel.hasUnsavedChanges)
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
        if viewModel.hasUnsavedChanges {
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
            page(content: content, response: response, form: form)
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

    // MARK: - Page

    private func page(content: FormReviewContent, response: FormResponse, form: CustomForm) -> some View {
        ScrollView {
            StaggeredStack(spacing: 0) {
                FormReviewHeader(
                    clientID: response.clientID, clientName: viewModel.client?.name ?? "", response: response,
                    form: form, formatters: formatters
                )
                if let offered = viewModel.formWithoutPoints {
                    FormPointsOfferLine { edited = offered }.padding(.top, Spacing.row)
                }
                FormReviewResults(
                    content: content, gap: viewModel.comparisonGap, firstName: firstName, formatters: formatters
                ) { sheet = .points }
                if !viewModel.isNew { note }
                answers(content)
                if !viewModel.officeQuestions.isEmpty {
                    FormOfficeCard(questions: viewModel.officeQuestions, values: $viewModel.office)
                }
                if let kept = viewModel.remembered { rememberedNotice(kept).padding(.top, Spacing.lg) }
                if let comparison = content.comparison { compareRow(comparison) }
                if viewModel.isNew { note }
                FooterNote(text: "formReview.onlyYou", icon: .lock).padding(.top, Spacing.md)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("formReview.scroll")
        .safeAreaInset(edge: .bottom) { bar }
    }

    private func answers(_ content: FormReviewContent) -> some View {
        FormAnswersLine(
            lines: FormAnswerLine.make(content), shows: content.comparison == nil ? .all : shows,
            filter: content.comparison == nil ? nil : AnyView(filter), keptQuestionIDs: viewModel.keptQuestionIDs,
            rememberTitle: viewModel.remembered == nil && viewModel.fieldUpdates.isEmpty
                ? "formRemember.title" : "formRemember.another"
        ) { id in
            rememberedQuestionID = id
            sheet = .remember
        }
    }

    /// What the line shows, and which earlier answer it is compared with.
    private var filter: some View {
        FilterMenu(
            selection: $shows, all: .all, options: [.changed],
            label: { Text($0 == .all ? "formReview.filter.all" : "formReview.filter.changed") },
            identifier: "formReview.filter", optionIdentifier: { "formReview.filter.\($0.rawValue)" },
            shortLabel: { Text($0 == .all ? "formReview.filter.all" : "formReview.filter.changedShort") },
            title: Text("formReview.filter.show"), more: AnyView(compareWith)
        )
    }

    private var compareWith: some View {
        Section {
            Picker(selection: Binding(get: { viewModel.chosenCandidateID }, set: { viewModel.comparedID = $0 })) {
                ForEach(viewModel.candidates) { candidate in
                    Text(verbatim: candidateWords(candidate))
                        .tag(Optional(candidate.id))
                        .accessibilityIdentifier("formReview.compareWith.\(candidate.id.uuidString)")
                }
            } label: {
                Text("formReview.filter.compareWith")
            }
            .pickerStyle(.inline)
        } header: {
            Text("formReview.filter.compareWith")
        }
    }

    /// "Oct 15 · 3 points".
    private func candidateWords(_ candidate: FormResponseReviewViewModel.Candidate) -> String {
        let day = formatters.recentDay(candidate.date, now: Date())
        guard let points = candidate.points else { return day }
        let total = LocalizedStringResource("formReview.compare.pointsOnly", defaultValue: "\(points) points")
            .resolved(in: locale)
        return "\(day) · \(total)"
    }

    /// The versions, what could not be compared and both totals: the details behind what the line shows.
    private func compareRow(_ comparison: FormReviewContent.Comparison) -> some View {
        ListCard {
            Button { sheet = .comparison } label: {
                ListRowContent(title: Text("formReview.compare.title"), accessories: [.chevron]) {
                    EmptyView()
                } details: {
                    Text(verbatim: FormsWording.comparisonSummary(comparison, locale: locale))
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.row)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("formReview.compareRow")
        }
        .environment(\.isOnMist, false)
        .padding(.top, Spacing.lg)
    }

    private var note: some View {
        FormReviewNote(
            note: $viewModel.note, isReviewed: !viewModel.isNew, hasUnsavedNote: viewModel.hasUnsavedNote,
            isSaved: viewModel.noteSaved
        )
    }

    /// Finish, then the note she changed, then the next answer: one step at a time.
    @ViewBuilder
    private var bar: some View {
        if viewModel.isNew || viewModel.hasUnsavedChanges || viewModel.isSaving {
            FloatingDock {
                Button(action: viewModel.finish) {
                    Text(viewModel.isNew ? "formReview.finish"
                         : viewModel.hasUnsavedOffice ? "formReview.save" : "formReview.saveNote")
                }
                .buttonStyle(viewModel.isNew ? .belloPrimary : .belloSecondary)
                .buttonLoading(viewModel.isSaving)
                .accessibilityIdentifier("formReview.finish")
            }
        } else if let next = viewModel.next, let onNext {
            FloatingDock {
                FormNextAnswerBar(clientID: next.clientID, clientName: next.clientName) { onNext(next) }
            }
        }
    }

    // MARK: - Remembered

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
            FormRememberSheet(
                viewModel: viewModel, words: words, formatters: formatters, startsAt: rememberedQuestionID
            )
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
