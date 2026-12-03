//
//  FormBuilderContentView.swift
//  BelloHub
//

import SwiftUI

/// The builder as in the prototype: title and description, the questions, "Result by points" (off by default), the
/// version and its responses, "View as client", and Save at the bottom. A saved form without Pro shows read-only
/// with Edit in place of Save, which opens the Pro sheet. Cancel asks before dropping changes.
struct FormBuilderContentView: View {
    @State private var viewModel: FormBuilderViewModel
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(viewModel: FormBuilderViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    /// Keys, not Strings: a ternary of literals would be a String and show the key itself.
    private var primaryTitle: LocalizedStringKey { viewModel.isReadOnly ? "formBuilder.edit" : "formBuilder.save" }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                if viewModel.isReadOnly {
                    StatusLine(text: Text("formBuilder.readOnly.note"), icon: .lock)
                        .accessibilityIdentifier("formBuilder.readOnly")
                }
                details
                FormBuilderQuestionsSection(viewModel: viewModel)
                FormBuilderPointsSection(viewModel: viewModel)
                if !viewModel.isNew { version }
                Button { viewModel.showsPreview = true } label: { Text("formBuilder.preview") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("formBuilder.preview")
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.bg)
        .sheetPrimaryAction(
            Text(primaryTitle), identifier: "formBuilder.save", isLoading: viewModel.isSaving, action: viewModel.save
        )
        .navigationTitle(Text("formBuilder.title"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(viewModel.hasChanges)
        .toolbar {
            if viewModel.hasChanges {
                ToolbarItem(placement: .cancellationAction) {
                    Button { asksDiscard = true } label: { Text("common.cancel") }
                        .accessibilityIdentifier("formBuilder.cancel")
                        .discardChangesDialog(
                            isPresented: $asksDiscard, identifier: "formBuilder.discard", onDiscard: { dismiss() }
                        )
                }
            }
        }
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave { dismiss() }
        }
        .belloSheet(item: $viewModel.editedQuestion) { edit in
            FormQuestionEditorSheet(
                question: edit.question, number: edit.number, scoresPoints: viewModel.draft.scoresPoints,
                indicators: viewModel.draft.indicators,
                onSave: { viewModel.save($0) },
                onDelete: edit.number == nil ? nil : { viewModel.deleteQuestion(edit.question.id) }
            )
        }
        .belloSheet(item: $viewModel.editedIndicator) { edit in
            FormIndicatorEditorSheet(
                indicator: edit.indicator, isNew: edit.isNew, maxPoints: viewModel.maxPoints(for: edit.indicator),
                canDelete: !edit.isNew && viewModel.canRemoveIndicator,
                onSave: { viewModel.save($0) },
                onDelete: { viewModel.deleteIndicator(edit.indicator.id) }
            )
        }
        .belloSheet(isPresented: $viewModel.showsPreview) { FormPreviewSheet(form: viewModel.publicForm) }
        .belloSheet(isPresented: $viewModel.showsPro) { FormsProSheet() }
    }

    // MARK: - Sections

    private var details: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            BelloTextField(
                title: "formBuilder.field.title", text: $viewModel.draft.title,
                errorMessage: viewModel.hasTitleIssue ? "formBuilder.issue.noTitle" : nil,
                identifier: "formBuilder.titleField"
            )
            BelloNoteField(
                title: Text("formBuilder.field.details"), text: $viewModel.draft.details,
                prompt: "formBuilder.field.details.prompt", identifier: "formBuilder.detailsField"
            )
        }
        .disabled(viewModel.isReadOnly)
    }

    private var version: some View {
        SettingsSection(title: "formBuilder.section.version") {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(LocalizedStringResource(
                    "formBuilder.version.current", defaultValue: "Current version: \(viewModel.stored?.version ?? 1)"
                ))
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                responses
                versionNote
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard()
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("formBuilder.version")
        }
    }

    @ViewBuilder
    private var responses: some View {
        let count = viewModel.responseCount
        Group {
            if let count, count > 0 {
                Text(verbatim: [
                    FormsWording.responses(count).resolved(in: locale),
                    LocalizedStringResource("formBuilder.responses.where").resolved(in: locale)
                ].joined(separator: " · "))
            } else {
                Text("forms.row.noResponses")
            }
        }
        .font(Typography.meta)
        .foregroundStyle(Palette.ink2)
    }

    @ViewBuilder
    private var versionNote: some View {
        Group {
            if viewModel.createsVersion {
                let next = viewModel.nextVersion
                Text(LocalizedStringResource(
                    "formBuilder.version.next",
                    defaultValue: "Saving makes version \(next). Answers already in stay as they are."
                ))
            } else {
                Text("formBuilder.version.note")
            }
        }
        .font(Typography.footnote)
        .foregroundStyle(Palette.ink2)
    }
}
