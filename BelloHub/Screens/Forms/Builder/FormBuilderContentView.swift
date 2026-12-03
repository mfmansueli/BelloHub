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
        .background(Palette.bg)
        .toolbar { toolbar }
        .interactiveDismissDisabled(viewModel.autosave == .failed)
        .onAppear(perform: viewModel.resume)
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
                details
                FormBuilderQuestionsSection(viewModel: viewModel)
                if !viewModel.draft.questions.isEmpty {
                    FormBuilderPointsSection(viewModel: viewModel).id(Self.pointsID)
                }
                introduction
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
            if viewModel.canTest { testButton.motionBar() }
        }
        .navigationTitle(Text("formBuilder.title"))
        .navigationSubtitle(Text(subtitle))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            BelloTextField(
                title: "formBuilder.field.title", text: $viewModel.draft.title,
                errorMessage: viewModel.hasTitleIssue ? "formBuilder.issue.noTitle" : nil,
                identifier: "formBuilder.titleField"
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

    /// What clients read before the questions: after what every form needs (the board draws the title, the questions
    /// and the points).
    private var introduction: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            BelloNoteField(
                title: Text("formBuilder.field.details"), text: $viewModel.draft.details,
                prompt: "formBuilder.field.details.prompt", identifier: "formBuilder.detailsField"
            )
            .disabled(viewModel.isReadOnly)
            .onChange(of: viewModel.draft.details) { viewModel.changed() }
            // The page around her words is in the client's language; her own words are never translated.
            StatusLine(text: Text("formBuilder.language"), icon: .info)
                .accessibilityIdentifier("formBuilder.language")
        }
    }

    private var testButton: some View {
        Button { viewModel.showsTest = true } label: {
            Label { Text("formBuilder.test") } icon: { Image(icon: .play) }
        }
        .buttonStyle(.belloSecondary)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("formBuilder.test")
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

    private func words(_ key: LocalizedStringResource) -> String {
        key.resolved(in: locale)
    }
}
