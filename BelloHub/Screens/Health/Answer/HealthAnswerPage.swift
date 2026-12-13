//
//  HealthAnswerPage.swift
//  BelloHub
//

import SwiftUI

/// The health form on the one answer page (F16, CV-RE1, D306), shown by `ClientAnswerView`: who answered, when and
/// how; the allergies she wrote first, with "Keep on record" while the record does not have them yet (AL-02, CV-RE3);
/// what changed since her earlier form; the answers, folded after the first few with "See all"; the line for a form
/// filled in for someone under 18 (D173). Opening it is looking at it (D231). A page that cannot open is the brand art
/// with Try again (CV-RE4, D275). The papers, consents and patch tests live on the record's Documents.
struct HealthAnswerPage: View {
    @State private var viewModel: ClientHealthViewModel
    @State private var showsAll = false
    @State private var keeps = false
    @State private var isKeeping = false
    @State private var keepFailed = false
    @Environment(\.locale) private var locale

    /// Answers shown before "See all".
    private static let foldedCount = 4

    init(viewModel: @autoclosure () -> ClientHealthViewModel) {
        _viewModel = State(initialValue: viewModel())
    }

    var body: some View {
        @Bindable var model = viewModel
        content
            .onClientMist(viewModel.clientID)
            .navigationTitle(Text("clientRecord.documents.healthForm"))
            .navigationBarTitleDisplayMode(.inline)
            .task { await viewModel.load() }
            .belloSheet(item: $model.consentSheet, onDismiss: viewModel.reload) { sheet in
                ConsentRecordSheet(viewModel: sheet)
            }
            .belloSheet(isPresented: $keeps) { keepSheet }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.hasLoaded {
            if let form = viewModel.shownForm { page(form) } else { missingState }
        } else if viewModel.errorMessage != nil {
            EmptyState(
                // The page is her answers, not the profile (CV-RE4).
                icon: .document, title: Text("formAnswers.failed.title"), message: Text("healthAnswer.openFailed"),
                actions: [.primary(Text("common.tryAgain"), id: "healthAnswer.retry", action: viewModel.reload)]
            )
            .accessibilityIdentifier("healthAnswer.error")
            .centeredOnScreen()
        } else {
            loadingState
        }
    }

    private var loadingState: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Skeleton(height: 72, cornerRadius: Radius.card)
            Skeleton(height: 220, cornerRadius: Radius.card)
        }
        .padding(Spacing.gutter)
        .frame(maxHeight: .infinity, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("clientRecord.documents.healthForm"))
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier("healthAnswer.loading")
    }

    /// The form was deleted with the client's data while she had the record open.
    private var missingState: some View {
        EmptyState(
            icon: .document, title: Text("healthAnswer.missing.title"), message: Text("healthAnswer.missing.message")
        )
        .accessibilityIdentifier("healthAnswer.missing")
        .centeredOnScreen()
    }

    // MARK: - Page

    private func page(_ form: HealthForm) -> some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                ClientAnswerHeader(
                    clientID: viewModel.clientID, clientName: viewModel.client?.name ?? "", line: headerLine(form),
                    identifier: "healthAnswer.header"
                )
                if form.isForMinor {
                    HealthMinorLine(onRecordConsent: viewModel.startGuardianConsent)
                }
                if !viewModel.answerAllergies.isEmpty { allergies }
                if !viewModel.changes.isEmpty { changes }
                answers(form)
                FooterNote(text: "healthAnswer.privacy", icon: .lock)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
        .refreshable { await viewModel.load() }
        .accessibilityIdentifier("healthAnswer.page")
    }

    /// "Health form · yesterday, 18:20 · through the link" for an answer that came by link; otherwise who and when.
    private func headerLine(_ form: HealthForm) -> String {
        guard form.importedFromItemID != nil, let signedAt = form.signedAt else { return viewModel.headerLine }
        let title = BidiIsolate.wrap(LocalizedStringResource("clientRecord.documents.healthForm").resolved(in: locale))
        let moment = BidiIsolate.wrap(viewModel.formatters.recentMoment(signedAt, now: Date(), midSentence: true))
        return LocalizedStringResource("healthAnswer.header", defaultValue: "\(title) · \(moment) · through the link")
            .resolved(in: locale)
    }

    // MARK: - Sections

    private var allergies: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader("healthAnswer.allergies", placement: .inline)
            ListCard(dividerInset: Spacing.md) {
                RowWithEnd(title: allergyWords) {
                    Text(verbatim: allergyWords)
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.coralText)
                        .padding(.vertical, Spacing.row)
                } end: {
                    if !viewModel.allergiesToKeep.isEmpty {
                        Button { keeps = true } label: { Text("keepOnRecord.title") }
                            .buttonStyle(.belloLink)
                            .accessibilityIdentifier("healthAnswer.keepAllergies")
                    }
                }
                .padding(.horizontal, Spacing.md)
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("healthAnswer.allergies")
        }
    }

    private var allergyWords: String { viewModel.formatters.list(viewModel.answerAllergies) }

    private var changes: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                title: Text("healthAnswer.changed"),
                trailing: .note(Text(verbatim: viewModel.formatters.number(viewModel.changes.count))),
                placement: .inline
            )
            ListCard(dividerInset: Spacing.md) {
                ForEach(viewModel.changes) { change in
                    LabeledValueRow(label: Text(verbatim: change.name)) {
                        Text(verbatim: "\(change.before ?? "–") → \(change.after)")
                    }
                    .accessibilityIdentifier("healthAnswer.changed.\(change.key)")
                }
            }
        }
    }

    private func answers(_ form: HealthForm) -> some View {
        let rows = viewModel.answerRows
        let folds = rows.count > Self.foldedCount && !showsAll
        return VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(
                title: Text("formReview.answers.title"),
                trailing: folds ? .action(
                    Text(LocalizedStringResource("healthAnswer.seeAll", defaultValue: "See all \(rows.count)")),
                    identifier: "healthAnswer.seeAll", perform: { showsAll = true }
                ) : .none,
                placement: .inline
            )
            HealthAnswersLine(viewModel: viewModel, form: form, limit: folds ? Self.foldedCount : nil)
        }
    }

    // MARK: - Keep on record

    private var keepSheet: some View {
        let record = viewModel.client?.allergies ?? []
        return KeepOnRecordSheet(
            clientID: viewModel.clientID, firstName: viewModel.clientFirstName,
            before: record.isEmpty ? nil : viewModel.formatters.list(record),
            after: viewModel.formatters.list(record + viewModel.allergiesToKeep), source: keepSource,
            canSave: !viewModel.allergiesToKeep.isEmpty, isSaving: isKeeping,
            failure: keepFailed ? LocalizedStringResource("clientProfile.allergies.saveFailed").resolved(in: locale)
                : nil,
            onSave: keep
        ) {
            KeepOnRecordPlaceRow(title: Text(KnowledgeSection.allergies.title))
        }
    }

    /// "From: Health form, yesterday, 18:20."
    private var keepSource: String? {
        guard let signedAt = viewModel.shownForm?.signedAt else { return nil }
        let title = BidiIsolate.wrap(LocalizedStringResource("clientRecord.documents.healthForm").resolved(in: locale))
        let moment = BidiIsolate.wrap(viewModel.formatters.recentMoment(signedAt, now: Date(), midSentence: true))
        return LocalizedStringResource("keepOnRecord.source", defaultValue: "From: \(title), \(moment).")
            .resolved(in: locale)
    }

    private func keep() {
        Task {
            isKeeping = true
            let kept = await viewModel.keepAllergies()
            isKeeping = false
            keepFailed = !kept
            if kept { keeps = false }
        }
    }
}
