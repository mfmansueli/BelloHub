//
//  ClientFileSheet.swift
//  BelloHub
//

import SwiftUI

/// "File" (D188 H2.5): an exam, a report or a prescription the client brought or sent on WhatsApp. The paper or file
/// first (Scan, Photo, File), then "What is it" as chips that change with her profession, the name and the day. It
/// goes to Documents → Kept → Files, sealed in the vault; the app never reads it. A saved file opens here to be renamed
/// or deleted. Close asks before throwing changes away.
struct ClientFileSheet: View {
    @Bindable var viewModel: ClientFileViewModel
    @State private var confirmsDiscard = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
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
        .pinnedHeader {
            SheetHeader(
                title: viewModel.isEditing ? "clientFile.title.edit" : "clientFile.title",
                subtitle: "clientFile.subtitle", closeLabel: "common.close", closeIdentifier: "clientFile.closeButton",
                closeQuestion: DiscardChangesDialog(
                    isPresented: $confirmsDiscard, identifier: "clientFile.discardButton", onDiscard: { dismiss() }
                ),
                onClose: close
            )
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) { saveBar }
        .onClientMist(viewModel.clientID)
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(viewModel.hasChanges)
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave { dismiss() }
        }
        .accessibilityIdentifier("clientFile.sheet")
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

    /// "What is it": a chip per kind, one at a time; the name field takes anything else.
    private var kindChips: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            FieldHeader("clientFile.kind")
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(viewModel.kinds) { kind in
                    let isOn = viewModel.draft.kindID == kind.id
                    Button { viewModel.choose(kind) } label: { Text(verbatim: kind.title) }
                        .buttonStyle(.belloChip(selected: isOn))
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                        .accessibilityIdentifier("clientFile.kind.\(kind.id)")
                }
            }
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

    private var saveBar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message)
                        .accessibilityAddTraits(.updatesFrequently)
                        .accessibilityIdentifier("clientFile.error")
                }
                Button { viewModel.save() } label: { Text("health.save") }
                    .buttonStyle(.belloPrimary)
                    .buttonLoading(viewModel.isSaving)
                    .disabled(!viewModel.canSave && !viewModel.isSaving)
                    .accessibilityIdentifier("clientFile.saveButton")
            }
        }
    }

    private func close() {
        if viewModel.hasChanges { confirmsDiscard = true } else { dismiss() }
    }
}
