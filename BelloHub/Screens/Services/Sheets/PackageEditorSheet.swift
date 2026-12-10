//
//  PackageEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// "New package" (D184, canvas P1, P2): which service, how many sessions and how often, then the same price card as a
/// service (`PriceCard`, D260: the package price first, how it shows on her page in four ways, and the live line
/// "Clients see: 6 sessions · $900"). It is information only: nothing is charged and no balance of paid sessions is
/// kept; when a client books it, her record gets a treatment plan of that many sessions (one note says both). Save in
/// the corner, over the mist. Checked while she types by `PackageRules`, the rule that decides on save.
///
/// Identifiers: `packageEditor.serviceRow` (its list `packageEditor.service.<index>`), `.sessionsStepper`,
/// `.intervalMenu`, the price card's `.priceField`, `.priceModeMenu`, `.priceLine`, `.priceError`, `.duplicateError`,
/// `.cancelButton`, `.saveButton`, `.deleteButton`, `.saveError`.
struct PackageEditorSheet: View {
    let mode: PackageEditorMode
    let viewModel: ServicesViewModel
    let formatters: Formatters

    @State private var draft: PackageDraft
    private let initialDraft: PackageDraft
    @State private var asksDiscard = false
    @State private var isSaving = false
    @State private var pendingDeletion: Service?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(mode: PackageEditorMode, viewModel: ServicesViewModel, formatters: Formatters) {
        self.mode = mode
        self.viewModel = viewModel
        self.formatters = formatters
        let start = mode.package.map { PackageDraft($0, locale: formatters.locale) } ?? PackageDraft()
        initialDraft = start
        _draft = State(initialValue: start)
    }

    private var bases: [Service] { PackageRules.baseServices(among: viewModel.services) }
    private var issues: [PackageFormIssue] {
        PackageRules.issues(in: draft, among: viewModel.services, editing: mode.package?.id, locale: locale)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if let message = viewModel.saveErrorMessage {
                        ErrorNotice(message: message).accessibilityIdentifier("packageEditor.saveError")
                    }
                    fields
                    if issues.contains(.duplicate) {
                        Text("services.package.duplicate").font(Typography.footnote).foregroundStyle(Palette.coralText)
                            .accessibilityIdentifier("packageEditor.duplicateError")
                    }
                    PriceCard(
                        amount: .typed($draft.priceText), display: $draft.priceDisplay,
                        offered: PackageRules.priceDisplayOptions, isNew: mode.package == nil, formatters: formatters,
                        label: "services.package.price", linePrefix: sessions,
                        focusesOnAppear: mode.focusesValue, idPrefix: "packageEditor"
                    )
                    Text(spoken: LocalizedStringResource(
                        "services.package.note",
                        defaultValue: """
                        Information only: the app doesn't charge or track paid sessions. Whoever books it gets a \
                        plan of \(draft.sessions) sessions in their record.
                        """
                    ), locale: locale)
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    if let package = mode.package { deleteButton(for: package).padding(.top, Spacing.lg) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.immediately)
            .environment(\.isOnMist, true)
            .background { MistBackdrop() }
            .navigationTitle(Text(mode.package == nil ? "services.package.addTitle" : "services.package.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
        .interactiveDismissDisabled(draft != initialDraft)
    }

    // MARK: - Parts

    private var fields: some View {
        ListCard(dividerInset: Spacing.md) {
            ChoiceLink(
                title: "services.package.service", value: bases.first { $0.id == draft.serviceID }?.name,
                identifier: "packageEditor.serviceRow"
            ) {
                ChoiceListView(
                    title: "services.package.service",
                    options: bases.map { ChoiceOption(id: $0.id, title: $0.name) },
                    selection: .single(Binding(get: { draft.serviceID }, set: { draft.serviceID = $0 })),
                    idPrefix: "packageEditor.service"
                )
            }
            StepperRow(
                value: $draft.sessions, range: PackageTerms.sessionsRange, identifier: "packageEditor.sessionsStepper"
            ) {
                LabeledValueRow(label: Text("services.package.sessions"), style: .setting, placement: .inset) {
                    Text(draft.sessions, format: .number).foregroundStyle(Palette.ink2)
                }
            }
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: 56)
            MenuRow(
                title: "services.package.interval", selection: $draft.intervalWeeks,
                value: interval(draft.intervalWeeks)
            ) {
                ForEach(PackageRules.intervalOptions(including: draft.intervalWeeks), id: \.self) { weeks in
                    Text(verbatim: interval(weeks)).tag(weeks)
                }
            }
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("packageEditor.intervalMenu")
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel) {
                if draft != initialDraft { asksDiscard = true } else { dismiss() }
            }
            .accessibilityIdentifier("packageEditor.cancelButton")
            .discardChangesDialog(
                isPresented: $asksDiscard, identifier: "packageEditor.discardButton", onDiscard: { dismiss() }
            )
        }
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton(title: Text("services.editor.saveAction"), action: save)
                .disabled(!issues.isEmpty || isSaving)
                .accessibilityIdentifier("packageEditor.saveButton")
        }
    }

    private func deleteButton(for package: Service) -> some View {
        Button(role: .destructive) { pendingDeletion = package } label: { Text("services.package.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("packageEditor.deleteButton")
            .serviceDeletionDialog(
                $pendingDeletion, viewModel: viewModel, identifier: "packageEditor.deleteConfirmButton",
                onSwitchOff: { package in
                    Task { await viewModel.setActiveAsync(false, for: package) }
                    dismiss()
                },
                onConfirm: { package in
                    Task { if await viewModel.delete(package, inEditor: true) { dismiss() } }
                }
            )
    }

    // MARK: - Text and actions

    /// "6 sessions": what the live line says before the price (P1).
    private var sessions: String {
        LocalizedStringResource("services.row.sessions", defaultValue: "\(draft.sessions) sessions")
            .resolved(in: locale)
    }

    /// "Every week", "Every 2 weeks".
    private func interval(_ weeks: Int) -> String {
        LocalizedStringResource("services.package.everyWeeks", defaultValue: "Every \(weeks) weeks")
            .resolved(in: locale)
    }

    private func save() {
        guard issues.isEmpty, !isSaving else { return }
        isSaving = true
        Task {
            let saved = await viewModel.savePackage(draft, editing: mode.package)
            isSaving = false
            if saved { dismiss() }
        }
    }
}
