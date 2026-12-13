//
//  FormTemplatesContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 6.14: the health questions as switches and how often she asks again. No consent texts (D55).
/// Saving makes a new version of the health form, so it cannot save on every tap: an editor with Save in the corner,
/// dimmed until something changed, and Back becomes Cancel with a change (MR-K2 A19a, R2, D332).
struct FormTemplatesContentView: View {
    @State private var viewModel: FormTemplatesViewModel
    /// The question open in "Your question": a new one has a key the list does not have yet.
    @State private var editingOwn: HealthOwnQuestion?
    @Environment(\.locale) private var locale

    init(repository: (any HealthRepository)?, profile: ProfileService, locale: Locale, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: FormTemplatesViewModel(
            repository: repository, profile: profile, locale: locale, toasts: toasts
        ))
    }

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.md) {
                ScreenIntro("formTemplates.askHelp")
                    .accessibilityIdentifier("formTemplates.askHelp")
                content
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xl)
        }
        .navigationTitle(Text("formTemplates.askTitle"))
        .navigationBarTitleDisplayMode(.inline)
        .editorToolbar(
            hasChanges: viewModel.hasChanges, canSave: viewModel.canSave, presentation: .pushed,
            idPrefix: "formTemplates", onSave: viewModel.save
        )
        .onClientMist(nil)
        .task { await viewModel.load() }
        .belloSheet(item: $editingOwn) { question in
            HealthOwnQuestionSheet(
                question: question,
                isNew: !viewModel.ownQuestions.contains { $0.key == question.key },
                onSave: viewModel.saveOwn,
                onDelete: { viewModel.deleteOwn(question.key) }
            )
        }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if !viewModel.hasLoaded {
            if viewModel.errorMessage != nil { errorState } else { loadingState }
        } else {
            if let message = viewModel.errorMessage {
                FailureNotice(message: message).accessibilityIdentifier("formTemplates.error")
            }
            questionsSection
            HealthOwnQuestionsSection(
                questions: viewModel.ownQuestions,
                onEdit: { editingOwn = $0 },
                onAdd: { editingOwn = HealthOwnQuestion(prompt: "", kind: .yesNo) }
            )
            reviewSection
            versionNote
        }
    }

    private var loadingState: some View {
        VStack(spacing: Spacing.sm) {
            Skeleton(height: 52)
            Skeleton(height: 52)
            Skeleton(height: 52)
        }
        .padding(.top, Spacing.section)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("formTemplates.title"))
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier("formTemplates.loading")
    }

    private var errorState: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            InlineNotice(style: .warning, title: "formTemplates.error.load")
            Button { viewModel.reload() } label: { Text("health.retry") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("formTemplates.retryButton")
        }
        .padding(.top, Spacing.md)
    }

    // MARK: - Sections

    private var questionsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "formTemplates.section.questions")
            ListCard(dividerInset: Spacing.md) {
                ForEach(viewModel.offered) { question in
                    ToggleRow(
                        title: question.name,
                        isOn: Binding(
                            get: { viewModel.isOn(question) }, set: { viewModel.setOn($0, for: question) }
                        ),
                        identifier: "formTemplates.question.\(question.key)"
                    )
                }
            }
            .environment(\.isOnMist, false)
            if viewModel.hasNoQuestionsOn {
                Text("formTemplates.needOne")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("formTemplates.needOne")
            }
        }
    }

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader(title: "formTemplates.section.ask")
            // Four fixed lengths: the native menu on one row (D108), titled by the header above it.
            MenuRow(
                title: "formTemplates.section.ask", selection: $viewModel.reviewMonths,
                value: monthsLabel(viewModel.reviewMonths), showsTitle: false
            ) {
                ForEach(HealthFormTemplateRules.reviewOptions, id: \.self) { months in
                    Text(verbatim: monthsLabel(months)).tag(months)
                }
            }
            .padding(.horizontal, Spacing.md)
            .belloCard(cornerRadius: Radius.tile)
            .environment(\.isOnMist, false)
            .accessibilityIdentifier("formTemplates.monthsMenu")
        }
    }

    private func monthsLabel(_ months: Int) -> String {
        LocalizedStringResource("formTemplates.months", defaultValue: "\(months) months").resolved(in: locale)
    }

    private var versionNote: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("formTemplates.versionNote").font(Typography.footnote).foregroundStyle(Palette.ink2)
            if let version = viewModel.currentVersion {
                Text(spoken: LocalizedStringResource(
                    "formTemplates.version", defaultValue: "Current version: \(version)"
                ), locale: locale)
                    .font(Typography.footnoteStrong)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("formTemplates.version")
            }
        }
        .padding(.top, Spacing.sm)
    }
}
