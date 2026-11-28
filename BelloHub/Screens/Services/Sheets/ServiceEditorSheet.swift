//
//  ServiceEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// 6.2 ServiceEdit: "New service" or an existing one (change it, switch it off, delete it). Opens as a native sheet
/// with its own navigation stack, because the contraindication picker is pushed inside it. The form is a `ServiceDraft`
/// that is checked while she types by the same rule that decides on save (`ServiceRules`), so a name that is taken or
/// a price that is not a number says so under the field instead of failing after the tap.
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
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(mode: ServiceEditorMode, viewModel: ServicesViewModel, formatters: Formatters) {
        self.mode = mode
        self.viewModel = viewModel
        self.formatters = formatters
        let start = mode.service.map(viewModel.draft(for:)) ?? viewModel.newDraft()
        initialDraft = start
        _draft = State(initialValue: start)
        _categories = State(initialValue: viewModel.categories(including: start.category))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let message = viewModel.saveErrorMessage {
                        ErrorNotice(message: message).accessibilityIdentifier("serviceEditor.saveError")
                    }
                    ServiceBasicsSection(draft: $draft, formatters: formatters, nameError: nameError)
                    ServiceTimingSection(draft: $draft, formatters: formatters)
                    ServiceCategorySection(draft: $draft, categories: $categories)
                    pageAndFollowUp
                    ServiceContraindicationsSection(draft: $draft, groups: viewModel.contraindicationGroups)
                    ServiceRemindersSection(draft: $draft, formatters: formatters)
                    offered
                    if let service = mode.service { deleteButton(for: service) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            // Immediately, unlike the short sheets: the form is three screens long and its price field has a number
            // pad with no return key, so scrolling to the settings below must put the keyboard away.
            .scrollDismissesKeyboard(.immediately)
            .background(Palette.bg)
            .navigationTitle(Text(mode.service == nil ? "services.editor.addTitle" : "services.editor.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: cancel) { Text("common.cancel") }
                        .accessibilityIdentifier("serviceEditor.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .safeAreaInset(edge: .bottom) { saveButton }
            .task { viewModel.loadContraindicationOptions() }
            .onDisappear { viewModel.dismissSaveError() }
        }
        // Its host makes "Service saved" wait until the sheet has closed, so it lands on the list.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
        .discardChangesDialog(
            isPresented: $asksDiscard, hasChanges: draft != initialDraft, identifier: "serviceEditor.discardButton",
            onDiscard: { dismiss() }
        )
        .deletionDialog(
            $pendingDeletion,
            title: { service in
                Text(spoken: LocalizedStringResource(
                    "services.delete.title", defaultValue: "Delete “\(service.name)”?"
                ), locale: locale)
            },
            message: { service in
                ServiceDeletionText.message(
                    upcoming: viewModel.upcomingVisitCount(for: service),
                    waiting: viewModel.waitingCount(for: service),
                    upcomingUnknown: viewModel.upcomingVisitsUnknown, locale: locale
                )
            },
            confirm: DeletionConfirm(title: "services.delete.confirm", identifier: "serviceEditor.deleteConfirmButton"),
            onConfirm: delete
        )
    }

    // MARK: - Parts

    /// The price on her page (four ways) and the follow-up (five lengths or none): fixed options, so the native menu
    /// on a row each (D108).
    private var pageAndFollowUp: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md) {
                MenuRow(
                    title: "services.editor.priceVisibility", selection: $draft.priceDisplay,
                    value: text(draft.priceDisplay.label)
                ) {
                    ForEach(PriceDisplay.allCases, id: \.self) { mode in
                        Text(mode.label.localized(in: locale)).tag(mode)
                    }
                }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("serviceEditor.priceModeMenu")
                MenuRow(title: "onb.service.followUp", selection: $draft.followUpWeeks, value: followUpValue) {
                    Text("choice.none").tag(Int?.none)
                    ForEach(ServiceRules.followUpOptions(including: draft.followUpWeeks), id: \.self) { weeks in
                        Text(verbatim: formatters.weeks(weeks)).tag(Int?.some(weeks))
                    }
                }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("serviceEditor.followUpMenu")
            }
            Text("onb.service.followUpHint").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    private var followUpValue: String {
        draft.followUpWeeks.map(formatters.weeks)
            ?? LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale)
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
        Button { pendingDeletion = service } label: { Text("services.editor.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("serviceEditor.deleteButton")
    }

    private var saveButton: some View {
        Button(action: save) {
            if isSaving {
                ProgressView()
            } else {
                Text("services.editor.save")
            }
        }
        .buttonStyle(.belloPrimary)
        .disabled(!canSave || isSaving)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("serviceEditor.saveButton")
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

    // MARK: - Actions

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

    private func delete(_ service: Service) {
        Task {
            if await viewModel.delete(service, inEditor: true) { dismiss() }
        }
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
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
