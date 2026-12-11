//
//  ConsentRecordSheet.swift
//  BelloHub
//

import SwiftUI

/// "Signed paper" (D188 H2.4): a paper signed in person, a consent (D55) or her own health form (D60). The paper comes
/// first, as three tiles (Scan, Photo, File), because it is what she has in her hand; after a scan the name is read
/// from the sheet's title, on the iPhone with no AI, and she only checks it. Then what it is, the name, signed (on,
/// with today's date, as it starts) and the visit; the note waits under "More". Editing an existing record also offers
/// to delete it, under "More" too. A scan of one page is kept as a photo, several as a PDF (CLI-15). Close asks before
/// throwing changes away. Sealed in the vault when she saves; the paper itself stays with her. The sheet has its own
/// stack with the bar hidden (the header is `SheetHeader`), so the Visit row can push the client's visits (D108); the
/// pushed list shows its own bar with Back.
struct ConsentRecordSheet: View {
    @Bindable var viewModel: ConsentRecordViewModel
    @State private var confirmsDiscard = false
    @State private var showsMore = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            form
                .toolbarVisibility(.hidden, for: .navigationBar)
        }
        // A file that could not be added is said here; Saved and Deleted wait for the sheet to close.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(viewModel.hasChanges)
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                documentSection
                kindRow
                if viewModel.offersConsents { consentRow }
                labelField
                signedSection
                if !viewModel.visits.isEmpty { visitPicker }
                MoreOptionsDisclosure(isExpanded: $showsMore, identifier: "consent.more") {
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        BelloNoteField(
                            title: Text("consent.note"), text: $viewModel.draft.note, prompt: "healthForm.optional",
                            isSensitive: true, identifier: "consent.noteField"
                        )
                        if viewModel.isEditing { deleteButton }
                    }
                    .padding(.top, Spacing.sm)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.lg)
        }
        .pinnedHeader {
            SheetHeader(
                title: title,
                subtitle: "consent.subtitle", closeLabel: "common.close",
                closeIdentifier: "consent.closeButton",
                closeQuestion: DiscardChangesDialog(
                    isPresented: $confirmsDiscard, identifier: "consent.discardConfirmButton",
                    onDiscard: { dismiss() }
                ),
                onClose: close
            )
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) { saveBar }
        .onClientMist(viewModel.clientID)
        .onChange(of: viewModel.didSave) { _, didSave in
            if didSave { dismiss() }
        }
        .onAppear { showsMore = !viewModel.draft.note.isEmpty }
    }

    // MARK: - Parts

    /// A health form is not a consent: its buttons say "form" (CLI-25).
    private var isForm: Bool { viewModel.draft.kind == .healthForm }

    private var deleteLabel: LocalizedStringKey { isForm ? "consent.delete.form" : "consent.delete" }

    /// Follows the kind she has chosen, so a health form never reads "New consent".
    private var title: LocalizedStringKey {
        switch (viewModel.draft.kind == .healthForm, viewModel.isEditing) {
        case (_, false): "consent.title.paper"
        case (true, true): "consent.title.editForm"
        case (false, true): "consent.title.edit"
        }
    }

    /// Five fixed kinds: the inline native menu on one row (D108), the whole row its button.
    private var kindRow: some View {
        MenuRow(
            title: "consent.kind", selection: $viewModel.draft.kind,
            value: viewModel.draft.kind.title.resolved(in: locale)
        ) {
            ForEach(ConsentKind.allCases) { kind in
                Text(spoken: kind.title, locale: locale).tag(kind)
            }
        }
        .accessibilityIdentifier("consent.kindPicker")
        .padding(.horizontal, Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
        .environment(\.isOnMist, false)
    }

    /// "Which consent" (A21b, #2): one of hers, so the paper counts as signed in "Before you start", or none. The
    /// native inline menu on one row, like the kind.
    private var consentRow: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            MenuRow(
                title: "consent.which", selection: $viewModel.chosenConsentID,
                value: viewModel.consents.first { $0.formID == viewModel.chosenConsentID }?.title
                    ?? LocalizedStringResource("consent.which.none").resolved(in: locale)
            ) {
                Text("consent.which.none").tag(UUID?.none)
                ForEach(viewModel.consents, id: \.formID) { consent in
                    Text(verbatim: consent.title).tag(UUID?.some(consent.formID))
                }
            }
            .accessibilityIdentifier("consent.whichPicker")
            .padding(.horizontal, Spacing.md)
            .belloCard(cornerRadius: Radius.tile)
            .environment(\.isOnMist, false)
            if viewModel.chosenConsentID != nil {
                Text("consent.which.note")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("consent.which.note")
            }
        }
    }

    /// The switch and, while it is on, the day. The whole card is the native toggle, so VoiceOver finds one switch.
    /// A paper of one of her consents is signed by what it is: only the day stays (the switch repeated "Signed paper").
    private var signedSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if viewModel.chosenConsentID == nil {
                ToggleRow(
                    title: text("consent.signed"), subtitle: text("consent.signed.subtitle"),
                    isOn: $viewModel.draft.isSigned, identifier: "consent.signedToggle"
                )
                .belloCard()
                .environment(\.isOnMist, false)
            }
            if viewModel.draft.isSigned {
                DateFieldRow(
                    title: Text("consent.date").font(Typography.metaStrong).foregroundStyle(Palette.ink2),
                    selection: $viewModel.draft.signedAt, identifier: "consent.datePicker"
                )
                .tint(Palette.roseText)
            }
        }
    }

    /// The name, and under it, while it is the one read from the scanned sheet, a line that says so.
    private var labelField: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            BelloTextField(
                title: "consent.label", text: $viewModel.draft.label, prompt: "consent.label.prompt",
                isSensitive: true, identifier: "consent.labelField"
            )
            if viewModel.showsReadTitle {
                Text("consent.label.readFromPaper")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("consent.label.readFromPaper")
            }
        }
    }

    /// The paper first: the tiles, then the picture or file she gave, which she can remove.
    private var documentSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            FieldHeader(viewModel.draft.document == nil ? "paper.first" : "consent.document")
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
                PaperSourcePicker(
                    identifierPrefix: "consent", allowedFileTypes: viewModel.allowedFileTypes,
                    onScan: { pages in Task { await viewModel.attachScan(pages) } },
                    onPhoto: { data in Task { await viewModel.attachPhoto(data) } },
                    onFile: { outcome in Task { await viewModel.attachFile(outcome) } },
                    onUnavailable: viewModel.documentUnavailable
                )
            }
        }
    }

    /// The visit this document belongs to, if any (D108: a row that pushes the client's visits, "No visit" first).
    /// "No visit" is a real answer: a general consent is not tied to one.
    private var visitPicker: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            ChoiceLink(
                title: LocalizedStringResource("consent.visit"), value: chosenVisit,
                placeholder: LocalizedStringResource("consent.visit.none"), identifier: "consent.visitPicker"
            ) {
                ChoiceListView(
                    title: LocalizedStringResource("consent.visit"), options: visitOptions,
                    selection: .single($viewModel.draft.recordID), idPrefix: "consent.visit",
                    noneTitle: LocalizedStringResource("consent.visit.none").resolved(in: locale)
                )
            }
            .belloCard(cornerRadius: Radius.tile)
            .environment(\.isOnMist, false)
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) { viewModel.isConfirmingDelete = true } label: {
            Label { Text(deleteLabel) } icon: { Image(icon: .trash) }
        }
        .buttonStyle(.belloDestructive)
        .accessibilityIdentifier("consent.deleteButton")
        .anchoredConfirmation(
            Text(isForm ? "consent.delete.confirm.form" : "consent.delete.confirm"),
            isPresented: $viewModel.isConfirmingDelete
        ) {
            Button(role: .destructive) { viewModel.delete() } label: { Text(deleteLabel) }
                .accessibilityIdentifier("consent.deleteConfirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        }
    }

    private var saveBar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                // Level 3 (D125): a save that failed sits on a card next to the button that failed.
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message)
                        .accessibilityAddTraits(.updatesFrequently)
                        .accessibilityIdentifier("consent.error")
                }
                Button { viewModel.save() } label: { Text("health.save") }
                    .buttonStyle(.belloPrimary)
                    .buttonLoading(viewModel.isSaving)
                    // `canSave` is false while saving too: the spinner says it works, not a greyed-out button.
                    .disabled(!viewModel.canSave && !viewModel.isSaving)
                    .accessibilityIdentifier("consent.saveButton")
            }
        }
    }

    // MARK: - Private

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }

    private func close() {
        if viewModel.hasChanges { confirmsDiscard = true } else { dismiss() }
    }
}

// MARK: - Visit

/// The words of the Visit row and its pushed list.
private extension ConsentRecordSheet {
    /// The client's visits, newest first, and a link saved earlier to a visit no longer listed, which stays as it is
    /// and says so.
    var visitOptions: [ChoiceOption<UUID>] {
        var options = viewModel.visits.map { ChoiceOption(id: $0.id, title: $0.serviceName, subtitle: visitDay($0)) }
        if let linked = unavailableVisit { options.append(ChoiceOption(id: linked, title: unavailableTitle)) }
        return options
    }

    /// The chosen visit as the row shows it; nil reads "No visit".
    var chosenVisit: String? {
        if unavailableVisit != nil { return unavailableTitle }
        return viewModel.visits.first { $0.id == viewModel.draft.recordID }
            .map { "\($0.serviceName) · \(visitDay($0))" }
    }

    var unavailableVisit: UUID? {
        guard let linked = viewModel.draft.recordID, !viewModel.visits.contains(where: { $0.id == linked }) else {
            return nil
        }
        return linked
    }

    var unavailableTitle: String {
        LocalizedStringResource("consent.visit.unavailable").resolved(in: locale)
    }

    /// The visit day when she noted one, else the day it was written.
    func visitDay(_ record: TreatmentRecord) -> String {
        (record.performedAt ?? record.createdAt)
            .formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(locale))
    }
}
