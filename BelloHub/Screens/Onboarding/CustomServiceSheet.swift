//
//  CustomServiceSheet.swift
//  BelloHub
//

import SwiftUI

/// 1.5 Onb-4-CustomService (canvas O3). A service of the setup: one she names herself, or a row of the list she edits.
/// Only the basics: name, duration and category, the category from the shared choice list. Everything else comes from
/// the suggestion (follow-up, photos, aftercare) or the defaults of a new service, and the value is set later in
/// Services (D259), as the footnote says. An edited suggestion can go back to what was suggested; one of hers can be
/// removed, with Undo in a toast. Opens as a native sheet, its one action in the corner.
struct CustomServiceSheet: View {
    let mode: ServiceSheetMode
    let viewModel: OnboardingViewModel

    @State private var service: DraftService
    @State private var categories: [String]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(mode: ServiceSheetMode, viewModel: OnboardingViewModel) {
        self.mode = mode
        self.viewModel = viewModel
        let service = mode.row?.service ?? DraftService()
        _service = State(initialValue: service)
        _categories = State(initialValue: viewModel.serviceList.categories(including: service.category))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    fields
                    SetupCategoryRow(category: $service.category, categories: $categories)
                    FooterNote(text: "onb.service.laterNote", icon: nil)
                        .accessibilityIdentifier("customService.laterNote")
                    secondaryAction
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text(mode == .add ? "onb.service.title" : "services.editor.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() }
                        .accessibilityIdentifier("customService.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    ToolbarConfirmButton(
                        title: Text(mode == .add ? "onb.service.add" : "onb.service.save"), action: save
                    )
                        .disabled(!canSave)
                        .accessibilityIdentifier(mode == .add ? "customService.addButton" : "customService.saveButton")
                }
            }
        }
        .presentationDetents([.large])
        .toastHost(inPresentation: true)
    }

    // MARK: - Sections

    private var fields: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            fieldsCard
            if let nameError {
                Text(nameError).font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("customService.nameError")
            }
        }
    }

    private var fieldsCard: some View {
        ListCard(dividerInset: Spacing.md) {
            LabeledFieldRow(label: "onb.service.name") {
                // The row already names it: the field shows no prompt (D139j).
                // It grows, so a long name is read whole; a return never enters the name.
                TextField(text: nameBinding, prompt: Text(verbatim: ""), axis: .vertical) { Text("onb.service.name") }
                    .accessibilityIdentifier("customService.nameField")
            }
            LabeledFieldRow(label: "onb.service.duration") {
                // The whole row answers, not only the system menu's small capsule (F2-16).
                MenuRow(
                    title: "onb.service.duration", selection: $service.minutes,
                    value: formatters.minutes(service.minutes), showsTitle: false
                ) {
                    ForEach(durationOptions, id: \.self) { minutes in
                        Text(verbatim: formatters.minutes(minutes)).tag(minutes)
                    }
                }
                .accessibilityIdentifier("customService.durationMenu")
            }
        }
    }

    /// Back to the suggestion, only once something differs from it; remove, for one of hers.
    @ViewBuilder
    private var secondaryAction: some View {
        if let row = mode.row {
            if let suggestion = row.suggestion {
                if !edited.hasSameValues(as: DraftService(suggestion)) {
                    Button { restore(suggestion) } label: { Text("onb.service.restore") }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("customService.restoreButton")
                }
            } else {
                Button(role: .destructive) { remove(row) } label: { Text("onb.service.remove") }
                    .buttonStyle(.belloDestructive)
                    .accessibilityIdentifier("customService.removeButton")
            }
        }
    }

    private var nameBinding: Binding<String> {
        Binding(get: { service.name }, set: { service.name = $0.filter { !$0.isNewline } })
    }

    // MARK: - Rules

    /// What the fields say now.
    private var edited: DraftService {
        var current = service
        current.name = OnboardingRules.cleaned(service.name)
        current.category = OnboardingRules.cleaned(service.category)
        return current
    }

    private var issues: [ServiceDraftIssue] { viewModel.issues(in: edited, editing: mode.row) }

    private var canSave: Bool { issues.isEmpty }

    /// Shown only for a name that is wrong, not for an empty field she has not typed in yet.
    private var nameError: LocalizedStringKey? {
        if issues.contains(.nameTaken) { return "services.error.nameTaken" }
        if issues.contains(.nameTooLong) { return "services.error.nameTooLong" }
        return nil
    }

    /// The menu's durations, with the suggestion's own time even when it is not one of the usual steps.
    private var durationOptions: [Int] {
        let suggested = mode.row?.suggestion?.minutes ?? service.minutes
        return Set(ServiceRules.durationOptions(including: service.minutes) + [suggested]).sorted()
    }

    // MARK: - Actions

    private func save() {
        guard canSave else { return }
        let saved = mode.row.map { viewModel.saveService(edited, for: $0) } ?? viewModel.addCustomService(edited)
        if saved { dismiss() }
    }

    private func restore(_ suggestion: SuggestedService) {
        service = DraftService(suggestion, id: service.id)
    }

    private func remove(_ row: OnboardingServiceRow) {
        viewModel.removeService(row)
        dismiss()
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: viewModel.draft.currencyCode)
    }
}

#if DEBUG
#Preview {
    if let professions = try? ProfessionCatalog.loadBundled(localization: .en),
       let services = try? ServiceCatalog.loadBundled(localization: .en),
       let preset = try? RegionCatalog.loadBundled().preset(for: "US") {
        CustomServiceSheet(
            mode: .add,
            viewModel: OnboardingViewModel(
                draft: OnboardingDraft(preset: preset, timeZoneID: "America/New_York", localization: .en),
                catalog: SetupCatalog(professions: professions, services: services),
                profile: ProfileService(vault: VaultService(repository: nil)), onFinished: {}
            )
        )
        .environment(ToastService())
    }
}
#endif
