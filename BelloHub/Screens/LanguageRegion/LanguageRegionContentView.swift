//
//  LanguageRegionContentView.swift
//  BelloHub
//

import SwiftUI

/// The business region (the presets of docs/16-MARKETS.md), the business language, what that sets, the currency,
/// the week start and clock, the message previews, the words the app uses and the booking page languages. Nothing is
/// stored until Save.
struct LanguageRegionContentView: View {
    @State private var viewModel: LanguageRegionViewModel
    /// "Discard your changes?" when she leaves with something not saved (SET-22).
    @State private var confirmsDiscard = false

    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss

    init(
        profile: ProfileService, bookingSetup: BookingSetupService, regions: RegionCatalog, toasts: ToastService? = nil
    ) {
        _viewModel = State(initialValue: LanguageRegionViewModel(
            profile: profile, bookingSetup: bookingSetup, regions: regions, toasts: toasts
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("languageRegion.subtitle").font(Typography.body).foregroundStyle(Palette.ink2)
                notices
                AppLanguageSection()
                RegionSection(viewModel: viewModel)
                TimeZoneSection(options: viewModel.timeZoneOptions, selection: timeZoneBinding)
                BusinessLanguageSection(viewModel: viewModel)
                setsSection
                CurrencySection(viewModel: viewModel)
                weekSection
                messagesSection
                wordsSection
                PageLanguagesSection(viewModel: viewModel)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text("languageRegion.title"))
        .navigationBarTitleDisplayMode(.inline)
        // With changes not saved, Back becomes Cancel and asks first: a long screen with Save only at the top lost
        // them silently (SET-22). Without changes the system Back stays.
        .navigationBarBackButtonHidden(viewModel.hasUnsavedChanges)
        .toolbar {
            if viewModel.hasUnsavedChanges {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { confirmsDiscard = true }
                        .accessibilityIdentifier("languageRegion.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm, action: viewModel.save)
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("languageRegion.saveButton")
                    .keyboardShortcut(.defaultAction)
            }
        }
        .confirmationDialog(
            Text("clientForm.discard.title"), isPresented: $confirmsDiscard, titleVisibility: .visible
        ) {
            Button(role: .destructive) { dismiss() } label: { Text("clientForm.discard.confirm") }
                .accessibilityIdentifier("languageRegion.discardButton")
            Button(role: .cancel) {} label: { Text("clientForm.discard.keep") }
        }
        .task { await viewModel.loadPolicies() }
    }

    // MARK: - Sections

    @ViewBuilder
    private var notices: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message).accessibilityIdentifier("languageRegion.error")
        }
        if viewModel.saved {
            InlineNotice(style: .info, title: "languageRegion.saved")
                .accessibilityIdentifier("languageRegion.savedNotice")
                .task {
                    try? await Task.sleep(for: .seconds(3))
                    viewModel.dismissSaved()
                }
        }
    }

    private var setsSection: some View {
        SettingsSection(title: "languageRegion.section.sets") {
            ListCard(dividerInset: Spacing.md) {
                ForEach(viewModel.preview.rows) { row in
                    // Side by side only while both fit whole; else the value under its label (ROW-1).
                    LabelValueLayout {
                        Text(LocalizedStringKey(row.key)).font(Typography.meta).foregroundStyle(Palette.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(verbatim: row.value).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier(row.key)
                }
            }
        }
    }

    private var weekSection: some View {
        SettingsSection(title: "languageRegion.section.week") {
            WeekClockCard(firstWeekday: weekStartBinding, use24Hour: clockBinding)
        }
    }

    /// Two quick replies and the cancellation rules, as a client in that language reads them.
    private var messagesSection: some View {
        SettingsSection(
            title: "languageRegion.section.messages", subtitle: "languageRegion.section.messages.subtitle"
        ) {
            VStack(alignment: .leading, spacing: Spacing.row) {
                ForEach(Array(viewModel.preview.messages.enumerated()), id: \.offset) { index, message in
                    previewBubble(message, identifier: "languageRegion.message.\(index)")
                }
                if !viewModel.preview.policyLines.isEmpty {
                    previewBubble(
                        viewModel.preview.policyLines.joined(separator: " "), identifier: "languageRegion.policyPreview"
                    )
                }
            }
        }
    }

    private func previewBubble(_ text: String, identifier: String) -> some View {
        Text(verbatim: text)
            .font(Typography.body)
            .foregroundStyle(Palette.ink)
            .environment(\.layoutDirection, viewModel.draft.localization.isRightToLeft ? .rightToLeft : .leftToRight)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.md)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .accessibilityIdentifier(identifier)
    }

    private var wordsSection: some View {
        SettingsSection(title: "languageRegion.section.words", subtitle: "languageRegion.section.words.subtitle") {
            ListCard(dividerInset: Spacing.md) {
                // Editable here since the setup no longer asks (routine-a item 3); saved with the rest on Save.
                // The shared menu row (ROW-1): "Müşterilerinize verdiğiniz ad" and its value never squeeze each other.
                MenuRow(
                    title: "languageRegion.clientTerm", selection: clientTermBinding,
                    value: viewModel.draft.clientTerm.titlePlural(in: locale),
                    titleFont: Typography.meta, titleColor: Palette.ink2
                ) {
                    ForEach(ClientTerm.allCases) { term in
                        Text(verbatim: term.titlePlural(in: locale)).tag(term)
                    }
                }
                .accessibilityIdentifier("languageRegion.clientTermMenu")
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("languageRegion.clientTermRow")
            }
        }
    }

    // MARK: - Bindings

    private var timeZoneBinding: Binding<String> {
        Binding(get: { viewModel.draft.timeZoneID }, set: { viewModel.setTimeZone($0) })
    }

    private var clientTermBinding: Binding<ClientTerm> {
        Binding(get: { viewModel.draft.clientTerm }, set: { viewModel.setClientTerm($0) })
    }

    private var weekStartBinding: Binding<Int> {
        Binding(get: { viewModel.weekConfig.firstWeekday }, set: { viewModel.setFirstWeekday($0) })
    }

    private var clockBinding: Binding<Bool> {
        Binding(get: { viewModel.weekConfig.use24Hour }, set: { viewModel.setUse24Hour($0) })
    }
}
