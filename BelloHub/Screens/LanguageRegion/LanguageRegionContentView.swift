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
    /// The section scrolled to the top; set once when the time-zone notice opens this screen at the time zone (D215).
    @State private var scrolledSection: String?

    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @Environment(MainNavigation.self) private var navigation: MainNavigation?

    private static let timeZoneAnchor = "languageRegion.timeZoneSection"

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
                notices
                AppLanguageSection()
                RegionSection(viewModel: viewModel)
                TimeZoneSection(options: viewModel.timeZoneOptions, selection: timeZoneBinding)
                    .id(Self.timeZoneAnchor)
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
            .scrollTargetLayout()
        }
        .scrollPosition(id: $scrolledSection, anchor: .top)
        .onAppear(perform: showTimeZoneIfAsked)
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
                        .discardChangesDialog(
                            isPresented: $confirmsDiscard, identifier: "languageRegion.discardButton",
                            onDiscard: { dismiss() }
                        )
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                ToolbarConfirmButton(action: viewModel.save)
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("languageRegion.saveButton")
            }
        }
        .task { await viewModel.loadPolicies() }
    }

    // MARK: - Sections

    /// The time-zone notice opened this screen to choose the business zone (D215): show that row, once.
    private func showTimeZoneIfAsked() {
        guard let navigation, navigation.languageRegionShowsTimeZone else { return }
        navigation.languageRegionShowsTimeZone = false
        scrolledSection = Self.timeZoneAnchor
    }

    /// A failed save only. The "Saved." box is gone (D125): Save greys out, the haptic plays and VoiceOver hears it.
    @ViewBuilder
    private var notices: some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message).accessibilityIdentifier("languageRegion.error")
        }
    }

    private var setsSection: some View {
        SettingsSection(title: "languageRegion.section.sets") {
            ListCard(dividerInset: Spacing.md) {
                ForEach(viewModel.preview.rows) { row in
                    LabeledValueRow(LocalizedStringKey(row.key), verbatim: row.value)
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
        MessageBubble {
            Text(verbatim: text).font(Typography.body)
        }
        .environment(\.layoutDirection, viewModel.draft.localization.isRightToLeft ? .rightToLeft : .leftToRight)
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
