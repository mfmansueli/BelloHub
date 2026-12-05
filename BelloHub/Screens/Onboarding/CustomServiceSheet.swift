//
//  CustomServiceSheet.swift
//  BelloHub
//

import SwiftUI

/// 1.5 Onb-4-CustomService. A service of the setup: one she names herself, or a row of the list she edits (name,
/// category, an optional price, the duration, when a client is due again, and two reminders). An edited suggestion can
/// go back to what was suggested; one of hers can be removed, with Undo in a toast. Opens as a native sheet.
struct CustomServiceSheet: View {
    let mode: ServiceSheetMode
    let viewModel: OnboardingViewModel

    @State private var service: DraftService
    @State private var priceText: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(mode: ServiceSheetMode, viewModel: OnboardingViewModel, locale: Locale = InterfaceLocale.current) {
        self.mode = mode
        self.viewModel = viewModel
        let service = mode.row?.service ?? DraftService()
        _service = State(initialValue: service)
        _priceText = State(initialValue: PriceInput.text(for: service.priceAmount, locale: locale))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    fields
                    followUp
                    reminders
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
            }
            .safeAreaInset(edge: .bottom) { saveButton.motionBar() }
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
            LabeledFieldRow(label: "onb.service.category") {
                TextField(text: $service.category, prompt: Text(verbatim: "")) {
                    Text("onb.service.category")
                }
                    .accessibilityIdentifier("customService.categoryField")
            }
            LabeledFieldRow(label: "onb.service.price") {
                PriceField(
                    text: $priceText, label: "onb.service.price", prompt: "onb.service.pricePrompt",
                    isInvalid: PriceInput(priceText, locale: locale).isInvalid
                )
                    .accessibilityIdentifier("customService.priceField")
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

    /// Five fixed lengths or none: the native menu on one row (D108), as in the service form.
    private var followUp: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md) {
                MenuRow(title: "onb.service.followUp", selection: $service.followUpWeeks, value: followUpValue) {
                    Text("choice.none").tag(Int?.none)
                    ForEach(ServiceRules.followUpOptions(including: service.followUpWeeks), id: \.self) { weeks in
                        Text(verbatim: formatters.weeks(weeks)).tag(Int?.some(weeks))
                    }
                }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("customService.followUpMenu")
            }
            Text("onb.service.followUpHint").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    private var followUpValue: String {
        service.followUpWeeks.map(formatters.weeks)
            ?? LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale)
    }

    private var reminders: some View {
        ListCard(dividerInset: Spacing.md) {
            ToggleRow(
                title: text("onb.service.photos"), subtitle: text("onb.service.photosHint"),
                isOn: $service.remindsPhotos, identifier: "customService.photosToggle"
            )
            ToggleRow(
                title: text("onb.service.aftercare"), subtitle: text("onb.service.aftercareHint"),
                isOn: $service.sharesAftercare, identifier: "customService.aftercareToggle"
            )
        }
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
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

    private var saveButton: some View {
        Button(action: save) { Text(mode == .add ? "onb.service.add" : "onb.service.save") }
            .buttonStyle(.belloPrimary)
            .disabled(!canSave)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
            .accessibilityIdentifier(mode == .add ? "customService.addButton" : "customService.saveButton")
    }

    private var nameBinding: Binding<String> {
        Binding(get: { service.name }, set: { service.name = $0.filter { !$0.isNewline } })
    }

    // MARK: - Rules

    private var parsedPrice: PriceInput { PriceInput(priceText, locale: locale) }

    /// What the fields say now.
    private var edited: DraftService {
        var current = service
        current.name = OnboardingRules.cleaned(service.name)
        current.category = OnboardingRules.cleaned(service.category)
        current.priceAmount = parsedPrice.amount
        return current
    }

    private var issues: [ServiceDraftIssue] { viewModel.issues(in: edited, editing: mode.row) }

    private var canSave: Bool { issues.isEmpty && !parsedPrice.isInvalid }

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
        priceText = ""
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
