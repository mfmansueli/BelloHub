//
//  ConsentRecordSheet.swift
//  BelloHub
//

import PhotosUI
import SwiftUI

/// The sheet that records a paper signed in person, a consent (D55) or her own health form (D60): what it is about,
/// her own label, signed or not and when, a note, and an optional photo or file of the real signed paper. Editing an
/// existing record also offers to delete it. The paper can be scanned with the document camera (CLI-15), one page as a
/// photo, several as a PDF. Close asks before throwing changes away. Sealed in the vault when she saves; the paper
/// itself stays with her.
struct ConsentRecordSheet: View {
    @Bindable var viewModel: ConsentRecordViewModel
    @State private var pickedPhoto: PhotosPickerItem?
    @State private var isImportingFile = false
    @State private var isScanning = false
    @State private var confirmsDiscard = false
    private let scanner: any DocumentScanning = VisionDocumentScanning.make()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SheetHeader(
                    title: title,
                    subtitle: "consent.subtitle", closeLabel: "common.close",
                    closeIdentifier: "consent.closeButton", onClose: close
                )
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    kindChips
                    BelloTextField(
                        title: "consent.label", text: $viewModel.draft.label, prompt: "consent.label.prompt",
                        isSensitive: true, identifier: "consent.labelField"
                    )
                    signedSection
                    BelloNoteField(
                        title: Text("consent.note"), text: $viewModel.draft.note, prompt: "healthForm.optional",
                        isSensitive: true, identifier: "consent.noteField"
                    )
                    documentSection
                    if !viewModel.visits.isEmpty { visitPicker }
                    if viewModel.isEditing { deleteButton }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.lg)
                .padding(.bottom, Spacing.lg)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) { saveBar }
        .background(Palette.bg)
        // A file that could not be added is said here; Saved and Deleted wait for the sheet to close.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(viewModel.hasChanges)
        .fullScreenCover(isPresented: $isScanning) {
            DocumentScannerSheet { pages in
                isScanning = false
                if let pages { Task { await viewModel.attachScan(pages) } }
            }
            .ignoresSafeArea()
        }
        .confirmationDialog(
            Text("clientForm.discard.title"), isPresented: $confirmsDiscard, titleVisibility: .visible
        ) {
            Button(role: .destructive) { dismiss() } label: { Text("clientForm.discard.confirm") }
                .accessibilityIdentifier("consent.discardConfirmButton")
            Button(role: .cancel) {} label: { Text("clientForm.discard.keep") }
        }
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave { dismiss() }
        }
        .onChange(of: pickedPhoto) { _, item in
            guard let item else { return }
            Task { await load(item) }
        }
        .fileImporter(isPresented: $isImportingFile, allowedContentTypes: viewModel.allowedFileTypes) { outcome in
            Task { await viewModel.attachFile(outcome) }
        }
        .confirmationDialog(
            Text(isForm ? "consent.delete.confirm.form" : "consent.delete.confirm"),
            isPresented: $viewModel.isConfirmingDelete, titleVisibility: .visible
        ) {
            Button(role: .destructive) { viewModel.delete() } label: { Text(deleteLabel) }
                .accessibilityIdentifier("consent.deleteConfirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        }
    }

    // MARK: - Parts

    /// A health form is not a consent: its buttons say "form" (CLI-25).
    private var isForm: Bool { viewModel.draft.kind == .healthForm }

    private var deleteLabel: LocalizedStringKey { isForm ? "consent.delete.form" : "consent.delete" }

    /// Follows the kind she has chosen, so a health form never reads "New consent".
    private var title: LocalizedStringKey {
        switch (viewModel.draft.kind == .healthForm, viewModel.isEditing) {
        case (true, false): "consent.title.newForm"
        case (true, true): "consent.title.editForm"
        case (false, false): "consent.title.new"
        case (false, true): "consent.title.edit"
        }
    }

    private var kindChips: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("consent.kind").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(ConsentKind.allCases) { kind in
                    Button { viewModel.draft.kind = kind } label: { Text(spoken: kind.title, locale: locale) }
                        .buttonStyle(.belloChip(selected: viewModel.draft.kind == kind))
                        .accessibilityAddTraits(viewModel.draft.kind == kind ? .isSelected : [])
                        .accessibilityIdentifier("consent.kind.\(kind.rawValue)")
                }
            }
        }
    }

    /// The switch and, while it is on, the day. The whole card is the native toggle, so VoiceOver finds one switch.
    private var signedSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ToggleRow(
                title: text("consent.signed"), subtitle: text("consent.signed.subtitle"),
                isOn: $viewModel.draft.isSigned, identifier: "consent.signedToggle"
            )
            .belloCard()
            if viewModel.draft.isSigned {
                DatePicker(selection: $viewModel.draft.signedAt, displayedComponents: .date) {
                    Text("consent.date").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                }
                .tint(Palette.roseText)
                .frame(minHeight: Spacing.touchTarget)
                .accessibilityIdentifier("consent.datePicker")
            }
        }
    }

    private var documentSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("consent.document").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            if let document = viewModel.draft.document {
                ConsentDocumentPreview(document: document)
                Button { viewModel.removeDocument() } label: {
                    Label { Text("consent.document.remove") } icon: { Image(icon: .trash) }
                }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("consent.removeDocumentButton")
            } else if viewModel.isPreparingDocument {
                HStack(spacing: Spacing.row) {
                    ProgressView().accessibilityHidden(true)
                    Text("treatmentFlow.photos.processing").font(Typography.body).foregroundStyle(Palette.ink2)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("consent.preparingDocument")
            } else {
                Text("consent.document.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
                FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                    if scanner.isAvailable {
                        Button(action: scan) {
                            Label { Text("consent.document.scan") } icon: { Image(icon: .scan) }
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("consent.scanButton")
                    }
                    PhotosPicker(selection: $pickedPhoto, matching: .images) {
                        Label { Text("consent.document.addPhoto") } icon: { Image(icon: .image) }
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("consent.addPhotoButton")
                    Button { isImportingFile = true } label: {
                        Label { Text("consent.document.addFile") } icon: { Image(icon: .document) }
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("consent.addFileButton")
                }
            }
        }
    }

    /// The visit this document belongs to, if any. "No visit" is a real answer: a general consent is not tied to one.
    private var visitPicker: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Picker(selection: $viewModel.draft.recordID) {
                Text("consent.visit.none").tag(UUID?.none)
                ForEach(viewModel.visits) { record in
                    Text(verbatim: visitTitle(record)).tag(UUID?.some(record.id))
                }
                // A link saved earlier to a visit that is no longer listed stays as it is, and says so.
                if let linked = viewModel.draft.recordID, !viewModel.visits.contains(where: { $0.id == linked }) {
                    Text("consent.visit.unavailable").tag(UUID?.some(linked))
                }
            } label: {
                Text("consent.visit")
            }
            .pickerStyle(.menu)
            .tint(Palette.roseText)
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("consent.visitPicker")
            Text("consent.visit.note").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    private func visitTitle(_ record: TreatmentRecord) -> String {
        let day = (record.performedAt ?? record.createdAt)
            .formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale))
        return "\(record.serviceName) · \(day)"
    }

    private var deleteButton: some View {
        Button(role: .destructive) { viewModel.isConfirmingDelete = true } label: {
            Label { Text(deleteLabel) } icon: { Image(icon: .trash) }
        }
        .buttonStyle(.belloDestructive)
        .accessibilityIdentifier("consent.deleteButton")
    }

    private var saveBar: some View {
        VStack(spacing: Spacing.sm) {
            if let message = viewModel.errorMessage {
                Text(verbatim: message)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("consent.error")
            }
            Button { viewModel.save() } label: { Text(isForm ? "consent.save.form" : "consent.save") }
            .buttonStyle(.belloPrimary)
            .buttonLoading(viewModel.isSaving)
            // `canSave` is false while saving too: the spinner says it works, not a greyed-out button.
            .disabled(!viewModel.canSave && !viewModel.isSaving)
            .accessibilityIdentifier("consent.saveButton")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }

    // MARK: - Private

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }

    private func close() {
        if viewModel.hasChanges { confirmsDiscard = true } else { dismiss() }
    }

    private func scan() {
        if scanner.answersAtOnce {
            let pages = scanner.scriptedPages()
            Task { await viewModel.attachScan(pages) }
        } else {
            isScanning = true
        }
    }

    private func load(_ item: PhotosPickerItem) async {
        defer { pickedPhoto = nil }
        guard let data = try? await item.loadTransferable(type: Data.self) else {
            viewModel.documentUnavailable()
            return
        }
        await viewModel.attachPhoto(data)
    }
}
