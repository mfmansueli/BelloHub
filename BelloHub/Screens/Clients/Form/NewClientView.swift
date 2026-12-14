//
//  NewClientView.swift
//  BelloHub
//

import SwiftUI

/// 4.2 NewClient, as a sheet: name, WhatsApp, email, tags and the private note, with the free-registration counter and
/// a way to import many people at once. Saving goes through the registration gate: it can open the new client's
/// profile, point at a client who already has the number, or show the paywall. Opened from the Clients tab it also
/// offers "Save and book" (CLI-18) at the bottom: the client is saved and New appointment opens for her; from New
/// appointment, the save already goes back to the booking, so it is not offered there. Save is in the corner, dimmed
/// until she typed something (CV-CL2, D271).
struct NewClientView: View {
    let onFinish: (ClientFormViewModel.Finish) -> Void
    let onOpenExisting: (UUID) -> Void
    /// "View clients" at the end of an import: closes this sheet too.
    let onViewClients: () -> Void
    /// "Save and book": nil hides the button.
    var onSaveAndBook: ((UUID) -> Void)?

    @State private var viewModel: ClientFormViewModel
    @State private var showsImport = false
    /// She pressed "Save and book": the save, also one that goes on after the paywall, ends in New appointment.
    @State private var booksAfterSave = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile
    @Environment(OptionCatalogService.self) private var options: OptionCatalogService?

    init(
        vault: VaultService, profile: ProfileService, registrar: any ClientRegistering,
        toasts: ToastService? = nil,
        onFinish: @escaping (ClientFormViewModel.Finish) -> Void, onOpenExisting: @escaping (UUID) -> Void,
        onViewClients: @escaping () -> Void, onSaveAndBook: ((UUID) -> Void)? = nil
    ) {
        _viewModel = State(initialValue: ClientFormViewModel(
            mode: .new, registrar: registrar, vault: vault, profile: profile, toasts: toasts
        ))
        self.onFinish = onFinish
        self.onOpenExisting = onOpenExisting
        self.onViewClients = onViewClients
        self.onSaveAndBook = onSaveAndBook
    }

    var body: some View {
        @Bindable var model = viewModel
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    ActionRow(
                        icon: .download, area: .clients, title: "clientForm.import.title",
                        subtitle: Text("clientForm.import.subtitle"),
                        identifier: "newClient.importRow", action: { showsImport = true }
                    )
                    ClientFormFields(viewModel: viewModel, idPrefix: "newClient", onOpenExisting: onOpenExisting)
                    ClientTagPicker(
                        tags: viewModel.tags, selected: viewModel.draft.tagIDs, idPrefix: "newClient",
                        onToggle: viewModel.toggleTag, onCreate: createTag,
                        onDeleted: viewModel.tagDeleted
                    )
                    allergiesRow
                    fieldLines
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        BelloNoteField(
                            title: Text("clientForm.note"), text: $model.draft.importantNote,
                            prompt: "clientForm.note.prompt", isSensitive: true, identifier: "newClient.noteField"
                        )
                        FooterNote(text: "clientForm.note.footer")
                    }
                    RegistrationLimitNote(usage: viewModel.usage)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .revealsFirstIssue(of: viewModel)
            .background(Palette.bg)
            .navigationTitle(Text(verbatim: title))
            .navigationBarTitleDisplayMode(.inline)
            .editorToolbar(
                hasChanges: viewModel.isDirty, canSave: !viewModel.isLoading, isSaving: viewModel.isSaving,
                idPrefix: "newClient"
            ) {
                booksAfterSave = false
                viewModel.save()
            }
            .safeAreaInset(edge: .bottom) { saveAndBookBar }
            // CV-CL3: a failed save stays on the form with what she typed, one notice with Try again.
            .failureNotice(viewModel.errorMessage, identifier: "newClient.failure") { viewModel.save() }
        }
        // A tag that could not be added, or a plan still missing after the paywall, is said here while it stays open.
        .toastHost(inPresentation: true)
        // Saved: the new profile that opens is the result (C04); the haptic says it as the sheet closes.
        .sensoryFeedback(.success, trigger: viewModel.finish) { _, new in
            if case .registered = new { true } else { false }
        }
        .presentationDetents([.large])
        .belloSheet(isPresented: $model.showsPaywall, onDismiss: viewModel.paywallClosed) { PaywallSheet() }
        .belloSheet(isPresented: $showsImport) {
            ImportClientsView(onViewClients: {
                showsImport = false
                onViewClients()
            })
        }
        .onChange(of: viewModel.finish) { _, finish in
            guard let finish else { return }
            if booksAfterSave, case .registered(let id) = finish, let onSaveAndBook {
                onSaveAndBook(id)
            } else {
                onFinish(finish)
            }
        }
        .task { await viewModel.refreshUsage() }
    }

    // MARK: - Parts

    /// "Add client", with the word she chose for the people she serves.
    private var title: String {
        let term = profile.clientTerm.singularText(in: locale)
        return LocalizedStringResource("clientForm.new.title", defaultValue: "Add \(term)").barTitle(in: locale)
    }

    /// AL-02 (D301), CV-CL2: what she is allergic to, from the first visit on, as one row under Tags ("Allergies ·
    /// Latex") that pushes her allergies list to tick; a new one typed there is used for this client only (What to
    /// record keeps the list). The row lists every name: allergies are few, and a count would hide which ones.
    private var allergiesRow: some View {
        let saved = options?.names(in: .allergy) ?? []
        let chosen = viewModel.draft.allergies
        return ChoiceLink(
            title: KnowledgeSection.allergies.titleResource,
            value: chosen.isEmpty ? nil : chosen.joined(separator: ChoiceSummary.separator),
            placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
            identifier: "newClient.allergiesRow"
        ) {
            ScrollView {
                OptionCheckList(
                    title: Text(KnowledgeSection.allergies.title), options: OptionNameRules.unique(saved + chosen),
                    isSelected: { OptionNameRules.match($0, in: viewModel.draft.allergies) != nil },
                    identifier: { "newClient.allergy.\($0)" }, onTap: viewModel.toggleAllergy,
                    newOption: OptionCheckList.NewOption(
                        sheetTitle: Text(KnowledgeSection.allergies.title), existing: saved,
                        identifier: "newClient.allergies.addOption"
                    ) { name, _ in viewModel.toggleAllergy(name) },
                    showsTitle: false
                )
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text(KnowledgeSection.allergies.title))
            .navigationBarTitleDisplayMode(.inline)
        }
        .belloCard(cornerRadius: Radius.tile)
        .task { await options?.loadIfNeeded() }
    }

    /// Decision 4 (D336): her What to record lines about the client, each answered the way About answers it.
    @ViewBuilder
    private var fieldLines: some View {
        let rows = viewModel.fieldLines(template: profile.template, professions: profile.profile?.professions ?? [])
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.md) {
                SectionHeader(title: Text(RecordFieldPlace.client.title))
                ForEach(rows) { row in
                    TreatmentFieldInput(
                        field: ClientFieldRows.formField(for: row),
                        value: Binding(get: { viewModel.answer(for: row) }, set: { viewModel.setAnswer($0, for: row) }),
                        idPrefix: "newClient"
                    )
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("newClient.fieldLines")
        }
    }

    /// "Save and book" from the Clients tab only: a task with a result, so it keeps the bottom (D271).
    @ViewBuilder
    private var saveAndBookBar: some View {
        if onSaveAndBook != nil {
            Button {
                booksAfterSave = true
                viewModel.save()
            } label: {
                Label { Text("clientForm.saveAndBook") } icon: { Image(icon: .calendar) }
            }
            .buttonStyle(.belloPrimary)
            .disabled(!viewModel.canSave || !viewModel.isDirty)
            .accessibilityIdentifier("newClient.saveAndBookButton")
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .motionBar()
        }
    }

    // MARK: - Actions

    private func createTag(_ name: String) {
        Task { await viewModel.addTag(named: name) }
    }
}

#if DEBUG
#Preview {
    ClientsPreviewHost { world in
        NewClientView(
            vault: world.vault, profile: world.profile, registrar: world.registration,
            onFinish: { _ in }, onOpenExisting: { _ in }, onViewClients: {}
        )
    }
}
#endif
