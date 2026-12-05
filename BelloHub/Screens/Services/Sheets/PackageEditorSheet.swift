//
//  PackageEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// "New package" (D184): which service, how many sessions, how often, the package price and how that price shows on
/// her page (Price, From or On request, like a service price). It is information only: nothing is charged and no
/// balance of paid sessions is kept. When a client books it, her record gets a treatment plan of that many sessions.
/// Checked while she types by `PackageRules`, the rule that decides on save.
///
/// Identifiers: `packageEditor.serviceRow` (its list `packageEditor.service.<index>`), `.sessionsStepper`,
/// `.intervalMenu`, `.priceField`, `.priceModeMenu`, `.duplicateError`, `.priceError`, `.cancelButton`,
/// `.saveButton`, `.deleteButton`, `.saveError`.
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
                    errors
                    Text("services.package.priceHint").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    Text(spoken: LocalizedStringResource(
                        "services.package.planHint",
                        defaultValue: """
                        When a client books it, their record gets a treatment plan of \(draft.sessions) sessions. \
                        You'll see which one they're on.
                        """
                    ), locale: locale)
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    if let package = mode.package { deleteButton(for: package).padding(.top, Spacing.lg) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(Palette.bg)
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
                LabelValueLayout(spacing: Spacing.sm) {
                    Text("services.package.sessions").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text(draft.sessions, format: .number).font(Typography.body).foregroundStyle(Palette.ink2)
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
            // Like the rows around it (bold label, value at the end): the form-field row's 96 pt label column broke
            // "Package price" onto its own line, with the field under it.
            LabelValueLayout(spacing: Spacing.sm) {
                Text("services.package.price").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    .accessibilityHidden(true)
                PriceField(
                    text: $draft.priceText, label: "services.package.price", prompt: "onb.service.pricePrompt",
                    isInvalid: issues.contains(.priceInvalid)
                )
                .accessibilityIdentifier("packageEditor.priceField")
            }
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: 56)
            MenuRow(
                title: "services.package.onPage", selection: $draft.priceDisplay,
                value: draft.priceDisplay.label.resolved(in: locale)
            ) {
                ForEach(PackageRules.priceDisplayOptions, id: \.self) { display in
                    Text(display.label.resolved(in: locale)).tag(display)
                }
            }
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("packageEditor.priceModeMenu")
        }
    }

    @ViewBuilder
    private var errors: some View {
        if issues.contains(.duplicate) {
            Text("services.package.duplicate").font(Typography.footnote).foregroundStyle(Palette.coralText)
                .accessibilityIdentifier("packageEditor.duplicateError")
        }
        if issues.contains(.priceInvalid) {
            Text("services.editor.priceInvalid").font(Typography.footnote).foregroundStyle(Palette.coralText)
                .accessibilityIdentifier("packageEditor.priceError")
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
            Button(action: save) { Text("services.package.save") }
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
                onConfirm: { package in
                    Task { if await viewModel.delete(package, inEditor: true) { dismiss() } }
                }
            )
    }

    // MARK: - Text and actions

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
