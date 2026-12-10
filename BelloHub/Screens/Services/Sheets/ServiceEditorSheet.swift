//
//  ServiceEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// 6.2 ServiceEdit (canvas `servicos-editor-2026-12`, E1-E16): "New service" or an existing one (change it, switch it
/// off, delete it). A native sheet over the mist with its own navigation stack, because the category list and the
/// contraindication picker are pushed inside it, and Save in the corner, dimmed until the service has a name. In the
/// order she thinks: the name; the price card (the value, how it shows on her page and the live "Clients see" line,
/// `PriceCard`); the length and the category; then only what exists (options and extra time come in through "Add to
/// service", E10, E11); "Suggested"; "Reminders"; and, when editing, "Offer this service" and Delete. The form is a
/// `ServiceDraft` checked while she types by the same rule that decides on save (`ServiceRules`), so a name that is
/// taken or a price that is not a number says so where it is instead of failing after the tap.
struct ServiceEditorSheet: View {
    let mode: ServiceEditorMode
    let viewModel: ServicesViewModel
    let formatters: Formatters

    @State private var draft: ServiceDraft
    /// The form as it opened, so Cancel asks before dropping what changed (SET-14).
    private let initialDraft: ServiceDraft
    @State private var asksDiscard = false
    @State private var categories: [String]
    @State private var isSaving = false
    @State private var pendingDeletion: Service?
    /// The parts she brought in through "Add to service" that hold nothing yet (E11).
    @State private var added: Set<ServiceEditorPart> = []
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(mode: ServiceEditorMode, viewModel: ServicesViewModel, formatters: Formatters) {
        self.mode = mode
        self.viewModel = viewModel
        self.formatters = formatters
        let start = mode.service.map(viewModel.draft(for:)) ?? viewModel.newDraft(category: mode.category)
        initialDraft = start
        _draft = State(initialValue: start)
        _categories = State(initialValue: viewModel.categories(including: start.category))
    }

    private var shownParts: [ServiceEditorPart] { ServiceEditorParts.shown(in: draft, added: added) }
    private var offeredParts: [ServiceEditorPart] { ServiceEditorParts.offered(in: draft, added: added) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let message = viewModel.saveErrorMessage {
                        ErrorNotice(message: message).accessibilityIdentifier("serviceEditor.saveError")
                    }
                    ServiceBasicsSection(draft: $draft, nameError: nameError)
                    priceCard
                    lengthAndCategory
                    if shownParts.contains(.options) {
                        ServiceOptionsSection(draft: $draft, formatters: formatters) { remove(.options) }
                    }
                    if shownParts.contains(.extraTime) {
                        ServiceTimingSection(draft: $draft, formatters: formatters) { remove(.extraTime) }
                    }
                    ServiceSuggestedSection(draft: $draft)
                    ServiceRemindersSection(
                        draft: $draft, formatters: formatters, groups: viewModel.contraindicationGroups
                    )
                    if !offeredParts.isEmpty { addToService }
                    if let service = mode.service {
                        offered
                        deleteButton(for: service)
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            // Immediately, unlike the short sheets: the form is long and its price field has a number pad with no
            // return key, so scrolling to the settings below must put the keyboard away.
            .scrollDismissesKeyboard(.immediately)
            .environment(\.isOnMist, true)
            .background { MistBackdrop() }
            .navigationTitle(Text(mode.service == nil ? "services.editor.addTitle" : "services.editor.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .task { viewModel.loadContraindicationOptions() }
            .onDisappear { viewModel.dismissSaveError() }
        }
        // Its host makes "Service saved" wait until the sheet has closed, so it lands on the list.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .interactiveDismissDisabled(draft != initialDraft)
    }

    // MARK: - Parts

    /// The value first, then how it shows, then the live line (E1-E7). With options the value is the lowest option's.
    private var priceCard: some View {
        PriceCard(
            amount: draft.options.isEmpty
                ? .typed($draft.priceText) : .fromOptions(draft.options.compactMap(\.priceAmount).min()),
            display: $draft.priceDisplay, isNew: mode.service == nil, formatters: formatters,
            focusesOnAppear: mode.focusesValue && draft.options.isEmpty, idPrefix: "serviceEditor"
        )
    }

    /// The length (a menu, from 5 min to 8 h, so it is never zero) and the category, under the price (E1). With options
    /// each option has its own length, so only the category stays.
    private var lengthAndCategory: some View {
        ListCard(dividerInset: Spacing.md) {
            if draft.options.isEmpty {
                MenuRow(
                    title: "onb.service.duration", selection: $draft.minutes, value: formatters.minutes(draft.minutes)
                ) {
                    ForEach(ServiceRules.durationOptions(including: draft.minutes), id: \.self) { minutes in
                        Text(verbatim: formatters.minutes(minutes)).tag(minutes)
                    }
                }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("serviceEditor.durationMenu")
            }
            ServiceCategorySection(draft: $draft, categories: $categories, viewModel: viewModel)
        }
    }

    /// "Add to service": a native menu with what the service has not got yet (E11).
    private var addToService: some View {
        Menu {
            ForEach(offeredParts) { part in
                Button { added.insert(part) } label: {
                    Text(title(of: part))
                    Text(detail(of: part))
                }
                .accessibilityIdentifier("serviceEditor.addTo.\(part.rawValue)")
            }
        } label: {
            AddRowLabel(title: "services.editor.addTo").padding(.horizontal, Spacing.md)
        }
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityIdentifier("serviceEditor.addToMenu")
    }

    private var offered: some View {
        ListCard(dividerInset: Spacing.md) {
            ToggleRow(
                title: text("services.editor.offered"), subtitle: text("services.editor.offeredHint"),
                isOn: $draft.isActive, identifier: "serviceEditor.activeToggle"
            )
        }
    }

    private func deleteButton(for service: Service) -> some View {
        Button(role: .destructive) { pendingDeletion = service } label: { Text("services.editor.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("serviceEditor.deleteButton")
            .serviceDeletionDialog(
                $pendingDeletion, viewModel: viewModel, identifier: "serviceEditor.deleteConfirmButton",
                onSwitchOff: { _ in switchOff() }, onConfirm: delete
            )
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel, action: cancel)
                .accessibilityIdentifier("serviceEditor.cancelButton")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "serviceEditor.discardButton", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton(title: Text("services.editor.saveAction"), action: save)
                .disabled(!canSave || isSaving)
                .accessibilityIdentifier("serviceEditor.saveButton")
        }
    }

    // MARK: - Rules

    private var issues: [ServiceFormIssue] { viewModel.issues(in: draft, editing: mode.service?.id) }

    private var canSave: Bool { issues.isEmpty }

    /// Shown only for a name that is wrong, not for an empty field she has not typed in yet.
    private var nameError: LocalizedStringKey? {
        if issues.contains(.nameTaken) { return "services.error.nameTaken" }
        if issues.contains(.nameTooLong) { return "services.error.nameTooLong" }
        return nil
    }

    // MARK: - Text

    private func title(of part: ServiceEditorPart) -> LocalizedStringKey {
        switch part {
        case .options: "services.options.title"
        case .extraTime: "services.timing.title"
        }
    }

    private func detail(of part: ServiceEditorPart) -> LocalizedStringKey {
        switch part {
        case .options: "services.editor.addTo.optionsDetail"
        case .extraTime: "services.editor.addTo.extraTimeDetail"
        }
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }

    // MARK: - Actions

    private func remove(_ part: ServiceEditorPart) {
        added.remove(part)
        draft = ServiceEditorParts.removing(part, from: draft)
    }

    private func cancel() {
        if draft != initialDraft { asksDiscard = true } else { dismiss() }
    }

    private func save() {
        guard canSave, !isSaving else { return }
        isSaving = true
        Task {
            let saved = await viewModel.save(draft, editing: mode.service)
            isSaving = false
            if saved { dismiss() }
        }
    }

    /// "Switch off instead" (E16): the form is saved switched off, with what else she changed.
    private func switchOff() {
        draft.isActive = false
        save()
    }

    private func delete(_ service: Service) {
        Task {
            if await viewModel.delete(service, inEditor: true) { dismiss() }
        }
    }
}

#if DEBUG
#Preview {
    let repository = InMemoryClientRecordRepository()
    return ServiceEditorSheet(
        mode: .add, viewModel: ServicesViewModel(repository: repository),
        formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "BRL")
    )
    .environment(ToastService())
}
#endif
