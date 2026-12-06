//
//  FormBuilderContentView.swift
//  BelloHub
//

import SwiftUI

/// The builder: title, questions in order, the optional result by points. Save and Test are always at hand, what she
/// writes is kept as a draft, and what is missing is said where it is fixed.
struct FormBuilderContentView: View {
    @State private var viewModel: FormBuilderViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.scenePhase) private var scenePhase
    @Environment(ProfileService.self) private var profile: ProfileService?
    private let startsAtPoints: Bool
    private let onNext: ((FormBuilderNext) -> Void)?
    private static let pointsID = "points"

    init(
        viewModel: FormBuilderViewModel, startsAtPoints: Bool = false, onNext: ((FormBuilderNext) -> Void)? = nil
    ) {
        _viewModel = State(initialValue: viewModel)
        self.startsAtPoints = startsAtPoints
        self.onNext = onNext
    }

    var body: some View {
        Group {
            if let saved = viewModel.savedForm {
                FormSavedView(form: saved) { next in
                    onNext?(next)
                    dismiss()
                }
            } else {
                ScrollViewReader { proxy in
                    editor.task { if startsAtPoints { proxy.scrollTo(Self.pointsID, anchor: .center) } }
                }
            }
        }
        .onClientMist(nil)
        .toolbar { toolbar }
        .interactiveDismissDisabled(viewModel.autosave == .failed)
        .onAppear(perform: viewModel.resume)
        .task { loadSuggestions() }
        .onDisappear(perform: viewModel.disappeared)
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave { dismiss() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { Task { await viewModel.keepNow() } }
        }
        .formBuilderSheets(viewModel)
    }

    // MARK: - Editor

    private var editor: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.section) {
                FormBuilderNotices(viewModel: viewModel)
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    details
                    introduction
                }
                FormBuilderQuestionsSection(viewModel: viewModel)
                if !viewModel.draft.questions.isEmpty {
                    FormBuilderPointsSection(viewModel: viewModel).id(Self.pointsID)
                }
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message)
                        .accessibilityIdentifier("formBuilder.error")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("formBuilder.form")
        .safeAreaInset(edge: .bottom) {
            if viewModel.canTest { testButton }
        }
        .navigationTitle(Text("formBuilder.title"))
        .navigationSubtitle(Text(subtitle))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
    }

    /// The title is the page's big serif heading, edited where it is read, as the canvas draws it (FO-06): no box
    /// and no label over it. VoiceOver still reads "Title" and the words; a missing title is said under it.
    private var details: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            InlineTitleField(
                text: $viewModel.draft.title, label: Text("formBuilder.field.title"),
                prompt: Text("formBuilder.field.title"), font: Typography.screenTitle, showsRule: false,
                errorMessage: viewModel.hasTitleIssue ? Text("formBuilder.issue.noTitle") : nil,
                identifier: "formBuilder.titleField", startsFocused: startsInTitle
            )
            if viewModel.isCopy {
                InlineNotice(
                    style: .info, title: "formBuilder.copy.title", message: "formBuilder.copy.message", icon: .copy
                )
                .accessibilityIdentifier("formBuilder.copy")
            }
        }
        .disabled(viewModel.isReadOnly)
        .onChange(of: viewModel.draft.title) { viewModel.changed() }
    }

    /// What clients read before the questions, right under the title as they read it (D163, F5; canvas FO-06): plain
    /// words edited in place, with the prompt saying what goes there while it is empty.
    private var introduction: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            InlineTextField(
                text: $viewModel.draft.details, label: Text("formBuilder.field.details"),
                prompt: Text("formBuilder.field.details.prompt"), axis: .vertical, style: .plain,
                identifier: "formBuilder.detailsField"
            )
            .disabled(viewModel.isReadOnly)
            .onChange(of: viewModel.draft.details) { viewModel.changed() }
            // The page around her words is in the client's language; her own words are never translated.
            StatusLine(text: Text("formBuilder.language"), icon: .info)
                .accessibilityIdentifier("formBuilder.language")
        }
    }

    private var testButton: some View {
        FloatingDock {
            Button { viewModel.showsTest = true } label: {
                Label { Text("formBuilder.test") } icon: { Image(icon: .play) }
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("formBuilder.test")
        }
    }

    // MARK: - Bar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close) {
                Task { if await viewModel.close() { dismiss() } }
            }
            .accessibilityIdentifier("formBuilder.close")
            .keyboardShortcut(.cancelAction)
        }
        if viewModel.savedForm == nil {
            ToolbarItem(placement: .confirmationAction) {
                ToolbarConfirmButton(title: Text(primaryTitle), action: viewModel.save)
                    .disabled(!viewModel.canSave || viewModel.isSaving)
                    .accessibilityIdentifier("formBuilder.save")
            }
        }
    }

    /// Keys, not Strings: a ternary of literals would be a String and show the key itself.
    private var primaryTitle: LocalizedStringKey { viewModel.isReadOnly ? "formBuilder.edit" : "formBuilder.save" }

    private var subtitle: String {
        switch viewModel.autosave {
        case .idle: ""
        case .saving: words("formBuilder.draft.saving")
        case .saved: words(viewModel.isCopy ? "formBuilder.draft.copy" : "formBuilder.draft.saved")
        case .failed: words("formBuilder.draft.failed")
        }
    }

    /// A new form opens with the keyboard in its name (D188, B1).
    private var startsInTitle: Bool {
        viewModel.isNew && !viewModel.isCopy && viewModel.draft.title.isEmpty && viewModel.draft.questions.isEmpty
    }

    /// Her professions' photo and file suggestions, read once the builder shows.
    private func loadSuggestions() {
        let localization = AppLocalization(locale: locale)
        viewModel.requestSuggestions = FormRequestSuggestions(
            professions: profile?.profile?.professions ?? [],
            catalog: try? ProfessionCatalog.loadBundled(localization: localization)
        )
    }

    private func words(_ key: LocalizedStringResource) -> String {
        key.resolved(in: locale)
    }
}
