//
//  FormTemplatesContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 6.14: the health form's questions and how often she asks again. No consent texts (D55).
/// D364: one list of every question written in full, in the order the client reads them, the app's and hers mixed.
/// Every row answers to D363: the app's question switches off (its switch and the leading swipe) and moves, hers opens
/// its editor and has Edit and Delete trailing, and the long press holds Move up, Move down, Move to top and the row's
/// actions. The app's questions she switched off wait under "Switched off"; one switched back on returns to its place,
/// or comes last when it was already off.
/// Saving makes a new version of the health form, so it cannot save on every tap: an editor with Save in the corner,
/// dimmed until something changed, and Back becomes Cancel with a change (MR-K2 A19a, R2, D332). Delete on her
/// question asks first, from its row (D363, `healthOwnQuestionDeletionDialog`).
struct FormTemplatesContentView: View {
    @State private var viewModel: FormTemplatesViewModel
    /// The question open in "Your question": a new one has a key the list does not have yet.
    @State private var editingOwn: HealthOwnQuestion?
    /// Her question whose Delete was tapped, until she answers the question.
    @State private var pendingDeletion: HealthOwnQuestion?
    @Environment(\.locale) private var locale

    init(repository: (any HealthRepository)?, profile: ProfileService, locale: Locale, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: FormTemplatesViewModel(
            repository: repository, profile: profile, locale: locale, toasts: toasts
        ))
    }

    var body: some View {
        List {
            introSection
            content
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(Spacing.sm)
        .contentMargins(.top, Spacing.sm, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .healthOwnQuestionDeletionDialog($pendingDeletion, anchor: .row) { viewModel.deleteOwn($0.key) }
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

    private var introSection: some View {
        Section {
            ScreenIntro("formTemplates.askHelp")
                .accessibilityIdentifier("formTemplates.askHelp")
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
        }
    }

    @ViewBuilder
    private var content: some View {
        if !viewModel.hasLoaded {
            Section {
                Group {
                    if viewModel.errorMessage != nil { errorState } else { loadingState }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
        } else {
            if let message = viewModel.errorMessage {
                Section {
                    FailureNotice(message: message).accessibilityIdentifier("formTemplates.error")
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }
            questionsSection
            switchedOffSection
            reviewSection
        }
    }

    private var loadingState: some View {
        VStack(spacing: Spacing.sm) {
            Skeleton(height: 52)
            Skeleton(height: 52)
            Skeleton(height: 52)
        }
        .padding(.top, Spacing.md)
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

    /// Every question the client is asked, in her order, and "+ Add a question" last.
    private var questionsSection: some View {
        let rows = viewModel.askedRows
        let own = rows.compactMap { row -> String? in if case .own = row { row.key } else { nil } }
        return Section {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                let actions = actions(for: row, ownNumber: own.firstIndex(of: row.key).map { $0 + 1 })
                questionRow(row, ownNumber: own.firstIndex(of: row.key).map { $0 + 1 })
                    .swipeRowSwipes(actions)
                    .reorderActions(index: index, count: rows.count, move: viewModel.move) {
                        SwipeRowActionButtons(actions: actions, place: .menu)
                    }
            }
            Button { editingOwn = HealthOwnQuestion(prompt: "", kind: .yesNo) } label: {
                AddRowLabel(title: "formTemplates.own.add")
            }
            .buttonStyle(.belloRow)
            .listRowBackground(Palette.surface)
            .environment(\.isOnMist, false)
            .accessibilityIdentifier("formTemplates.own.addButton")
        } header: {
            sectionHeader("formTemplates.section.questions", identifier: "formTemplates.section.questions")
        } footer: {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                if viewModel.hasNoQuestionsOn {
                    Text("formTemplates.needOne")
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.coralText)
                        .accessibilityIdentifier("formTemplates.needOne")
                }
                sectionNote("formTemplates.orderNote")
            }
        }
    }

    /// The app's questions she switched off, in the catalog's order: the switch or the leading swipe asks one again.
    @ViewBuilder
    private var switchedOffSection: some View {
        let questions = viewModel.switchedOff
        if !questions.isEmpty {
            Section {
                ForEach(questions) { question in
                    appRow(question).swipeRowActions(actions(for: .app(question), ownNumber: nil))
                }
            } header: {
                sectionHeader("formTemplates.section.off", identifier: "formTemplates.section.off")
            } footer: {
                sectionNote("formTemplates.offNote")
            }
        }
    }

    private var reviewSection: some View {
        Section {
            // Four fixed lengths: the native menu on one row (D108), titled by the header above it.
            MenuRow(
                title: "formTemplates.section.ask", selection: $viewModel.reviewMonths,
                value: monthsLabel(viewModel.reviewMonths), showsTitle: false
            ) {
                ForEach(HealthFormTemplateRules.reviewOptions, id: \.self) { months in
                    Text(verbatim: monthsLabel(months)).tag(months)
                }
            }
            .listRowBackground(Palette.surface)
            .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
            .environment(\.isOnMist, false)
            .accessibilityIdentifier("formTemplates.monthsMenu")
        } header: {
            sectionHeader("formTemplates.section.ask", identifier: nil)
        } footer: {
            versionNote
        }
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

    // MARK: - Rows

    @ViewBuilder
    private func questionRow(_ row: HealthFormQuestionRow, ownNumber: Int?) -> some View {
        switch row {
        case .app(let question):
            appRow(question)
        case .own(let question):
            Button { editingOwn = question } label: {
                ListRowContent(title: Text(verbatim: question.prompt), accessories: [.chevron]) {
                    Text(HealthOwnQuestionWording.kind(question.asQuestion))
                }
            }
            .buttonStyle(.belloRow)
            .listRowBackground(Palette.surface)
            .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
            .environment(\.isOnMist, false)
            .confirmationRow(question.id)
            .accessibilityIdentifier("formTemplates.own.question.\(ownNumber ?? 0)")
        }
    }

    /// One of the app's questions: the sentence the client reads, how she answers it, and its switch.
    private func appRow(_ question: HealthQuestion) -> some View {
        ToggleRow(
            title: question.prompt,
            subtitle: HealthOwnQuestionWording.kind(question).resolved(in: locale),
            isOn: Binding(get: { viewModel.isOn(question) }, set: { viewModel.setOn($0, for: question) }),
            identifier: "formTemplates.question.\(question.key)",
            insetsContent: false
        )
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md))
        .environment(\.isOnMist, false)
    }

    /// The row's actions (D363): the app's question switches off or on; hers has Edit, then Delete.
    private func actions(for row: HealthFormQuestionRow, ownNumber: Int?) -> SwipeRowActions {
        var actions = SwipeRowActions()
        switch row {
        case .app(let question):
            actions.state = .init(
                isOn: viewModel.isOn(question), identifier: "formTemplates.switchAction.\(question.key)"
            ) { viewModel.setOn($0, for: question) }
        case .own(let question):
            let number = ownNumber ?? 0
            actions.edit = .init(identifier: "formTemplates.own.editAction.\(number)") { editingOwn = question }
            actions.delete = .init(
                title: Text("choice.action.delete"), identifier: "formTemplates.own.deleteAction.\(number)"
            ) { pendingDeletion = question }
        }
        return actions
    }

    // MARK: - Helpers

    /// The questions' header is also how the UI tests know the list has loaded: the version line is far below it.
    private func sectionHeader(_ key: LocalizedStringKey, identifier: String?) -> some View {
        SectionHeader(title: Text(key), placement: .inline, identifier: identifier)
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: 0, bottom: Spacing.sm, trailing: 0))
    }

    /// The small line under a card, in line with its title.
    private func sectionNote(_ key: LocalizedStringKey) -> some View {
        Text(key).font(Typography.footnote).foregroundStyle(Palette.ink2)
            .listRowInsets(EdgeInsets(top: Spacing.sm, leading: Spacing.xs, bottom: 0, trailing: Spacing.xs))
    }

    private func monthsLabel(_ months: Int) -> String {
        LocalizedStringResource("formTemplates.months", defaultValue: "\(months) months").resolved(in: locale)
    }
}
