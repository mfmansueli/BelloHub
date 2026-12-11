//
//  LanguageRegionContentView.swift
//  BelloHub
//

import SwiftUI

/// Language and region on the mist, a row of Preferences (MR-A3, D331): the app language, the business region (the
/// presets of docs/16-MARKETS.md), the time zone, the business language, the currency, the week start and clock, the
/// message previews (they show the date, time and money, so no "what this sets" list), the words the app uses and the
/// booking page languages. Every change saves at once; the big ones offer Undo.
struct LanguageRegionContentView: View {
    @State private var viewModel: LanguageRegionViewModel
    /// The section scrolled to the top; set once when the time-zone notice opens this screen at the time zone (D215).
    @State private var scrolledSection: String?

    @Environment(\.locale) private var locale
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
        .screenMist()
        .navigationTitle(Text("languageRegion.title"))
        .navigationBarTitleDisplayMode(.inline)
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
                // Editable here since the setup no longer asks (routine-a item 3); saved on change.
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
