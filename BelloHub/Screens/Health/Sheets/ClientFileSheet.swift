//
//  ClientFileSheet.swift
//  BelloHub
//

import SwiftUI

/// "File" (D188 H2.5): an exam, a report or a prescription the client brought or sent on WhatsApp. The paper or file
/// first (Scan, Photo, File), then "What is it" as a checked list that changes with her profession (CV-DO5, D274),
/// the name and the day. It goes to Documents → On file, sealed in the vault; the app never reads it. A saved file
/// opens here, from its detail's Edit, to be renamed or deleted. Save in the corner, Cancel asks before throwing
/// changes away (D271); a failed save is one notice at the top (D275).
struct ClientFileSheet: View {
    @Bindable var viewModel: ClientFileViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            form
                .navigationTitle(Text(viewModel.isEditing ? "clientFile.title.edit" : "clientFile.title"))
                .navigationBarTitleDisplayMode(.inline)
                .navigationSubtitle(Text("clientFile.subtitle"))
                .editorToolbar(
                    hasChanges: viewModel.hasChanges, canSave: viewModel.canSave, idPrefix: "clientFile",
                    onSave: viewModel.save
                )
                .failureNotice(viewModel.errorMessage, identifier: "clientFile.error")
                .onClientMist(viewModel.clientID)
        }
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave { dismiss() }
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                documentSection
                kindChips
                BelloTextField(
                    title: "clientFile.name", text: $viewModel.draft.label, prompt: "clientFile.name.prompt",
                    isSensitive: true, identifier: "clientFile.nameField"
                )
                DateFieldRow(
                    title: Text("clientFile.date").font(Typography.metaStrong).foregroundStyle(Palette.ink2),
                    selection: $viewModel.draft.date, identifier: "clientFile.datePicker"
                )
                .tint(Palette.roseText)
                if viewModel.isEditing { deleteButton }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.lg)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - Parts

    private var documentSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            FieldHeader(viewModel.draft.document == nil ? "paper.first" : "clientFile.document")
            if let document = viewModel.draft.document {
                ConsentDocumentPreview(document: document)
                if !viewModel.isEditing {
                    Button { viewModel.removeDocument() } label: {
                        Label { Text("consent.document.remove") } icon: { Image(icon: .trash) }
                    }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("clientFile.removeDocumentButton")
                }
            } else if viewModel.isPreparingDocument {
                HStack(spacing: Spacing.row) {
                    ProgressView().accessibilityHidden(true)
                    Text("treatmentFlow.photos.processing").font(Typography.body).foregroundStyle(Palette.ink2)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("clientFile.preparingDocument")
            } else {
                PaperSourcePicker(
                    identifierPrefix: "clientFile", allowedFileTypes: viewModel.allowedFileTypes,
                    onScan: { pages in Task { await viewModel.attachScan(pages) } },
                    onPhoto: { data in Task { await viewModel.attachPhoto(data) } },
                    onFile: { outcome in Task { await viewModel.attachFile(outcome) } },
                    onUnavailable: viewModel.documentUnavailable
                )
            }
        }
    }

    /// "What is it": a checked list, one at a time (D274); the name field takes anything else.
    private var kindChips: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            FieldHeader("clientFile.kind")
            InlineChoiceList(
                options: viewModel.kinds, isSelected: { viewModel.draft.kindID == $0.id },
                title: { Text(verbatim: $0.title) }, identifier: { "clientFile.kind.\($0.id)" },
                onSelect: { viewModel.choose($0) }
            )
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) { viewModel.isConfirmingDelete = true } label: {
            Label { Text("clientFile.delete") } icon: { Image(icon: .trash) }
        }
        .buttonStyle(.belloDestructive)
        .accessibilityIdentifier("clientFile.deleteButton")
        .anchoredConfirmation(Text("clientFile.delete.confirm"), isPresented: $viewModel.isConfirmingDelete) {
            Button(role: .destructive) { viewModel.delete() } label: { Text("clientFile.delete") }
                .accessibilityIdentifier("clientFile.deleteConfirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        }
    }
}
