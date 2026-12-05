//
//  MoreView.swift
//  BelloHub
//

import SwiftUI

/// 2.5 More, on the mist: the dark card with her name and face (which opens her account), then her business (services,
/// products, booking page, availability, credentials, team), the tags, record fields and forms of her clients, her
/// messages, her preferences (plan, notifications, integrations, privacy, help) and the lock. Sign out and delete
/// account live in Account (7.1). Rows that open a screen are `NavigationLink`s on the typed `MoreRoute`; the stack and
/// its destinations belong to `MoreTab`.
struct MoreView: View {
    @Environment(ProfileService.self) private var profile
    @Environment(AppLockService.self) private var lock
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(PublishingService.self) private var publishing
    @Environment(MainNavigation.self) private var navigation
    @Environment(FormResponseService.self) private var formResponses: FormResponseService?
    @Environment(\.locale) private var locale

    /// Her Appearance choices (D174), for the line under its row.
    @AppStorage(DefaultsKey.appearanceBackground) private var background = BackgroundChoice.standard
    @AppStorage(DefaultsKey.appearanceLightDark) private var lightDark = LightDarkChoice.standard

    /// The import sheet of 4.6, from the "Import contacts" row of the clients section (SET-25).
    @State private var showsImport = false

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                profileCard
                businessSection
                clientsSection
                messagesSection
                preferencesSection
                accountSection
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background { MistBackdrop() }
        .navigationTitle(Text("main.tab.more"))
        .toolbarTitleDisplayMode(.inlineLarge)
        // Her booking page and hours show under their rows; a failed read leaves the rows without a subtitle.
        .task { try? await bookingSetup.load(timeZoneID: profile.profile?.timeZoneID ?? TimeZone.current.identifier) }
        .task { await registration?.refreshUsage() }
        .belloSheet(isPresented: $showsImport) {
            ImportClientsView(
                businessRegionCode: profile.profile?.regionCode, clientTerm: profile.clientTerm,
                onViewClients: {
                    showsImport = false
                    navigation.selection = .clients
                }
            )
        }
    }

    // MARK: - Sections

    /// Her name with her face on the dark card (`ProfileHeader`); it opens her account (7.1).
    private var profileCard: some View {
        HeroCard {
            ProfileHeader(
                subtitles: subtitles, identifierPrefix: "more.profileCard", doorIdentifier: "more.profileCard",
                isOnHero: true, onOpenPrivacy: { navigation.openMore([.privacy]) },
                door: { label in NavigationLink(value: MoreRoute.account) { label } }
            )
        }
    }

    /// Her plan, the look of the app (D174), notifications, integrations, privacy and help (S10). The AI settings row
    /// (7.5) is hidden until the assistant ships in wave 6 (D69, D83): it only said "Not available yet".
    /// `MoreRoute.aiSettings` and `AISettingsView` stay for then, as the Team row's do.
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(Text("more.section.preferences"))
            ListCard(dividerInset: 72) {
                link(.plan, identifier: "more.planRow") {
                    SettingsRow(
                        icon: .star, area: .rest, title: Text("more.row.plan"), subtitle: planSubtitle,
                        showsChevron: true
                    )
                }
                link(.appearance, identifier: "more.appearanceRow") {
                    SettingsRow(
                        icon: .appearance, area: .rest, title: Text("more.row.appearance"),
                        subtitle: appearanceSubtitle, showsChevron: true
                    )
                }
                link(.notifications, identifier: "more.notificationsRow") {
                    SettingsRow(icon: .bell, area: .rest, title: Text("more.row.notifications"), showsChevron: true)
                }
                link(.integrations, identifier: "more.integrationsRow") {
                    SettingsRow(icon: .link, area: .rest, title: Text("more.row.integrations"), showsChevron: true)
                }
                link(.privacy, identifier: "more.privacyRow") {
                    SettingsRow(icon: .shield, area: .rest, title: Text("more.row.privacy"), showsChevron: true)
                }
                link(.help, identifier: "more.helpRow") {
                    SettingsRow(icon: .help, area: .rest, title: Text("more.row.help"), showsChevron: true)
                }
            }
        }
    }

    /// Services, products, the booking page, availability and credentials, above the clients as in the prototype. The
    /// Team row is hidden until teams exist (D62-13); `MoreRoute.team` and `TeamView` stay for then.
    private var businessSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(Text("more.section.business"))
            ListCard(dividerInset: 72) {
                link(.services, identifier: "more.servicesRow") {
                    SettingsRow(icon: .scissors, area: .rest, title: Text("more.row.services"), showsChevron: true)
                }
                link(.products, identifier: "more.productsRow") {
                    SettingsRow(icon: .box, area: .rest, title: Text("more.row.products"), showsChevron: true)
                }
                link(.bookingPage, identifier: "more.bookingPageRow") {
                    SettingsRow(
                        icon: .globe, area: .agenda, title: Text("more.row.bookingPage"),
                        subtitle: bookingPageSubtitle, showsChevron: true
                    )
                }
                link(.availability, identifier: "more.availabilityRow") {
                    SettingsRow(
                        icon: .clock, area: .agenda, title: Text("more.row.availability"),
                        subtitle: availabilitySubtitle, showsChevron: true
                    )
                }
                link(.credentials, identifier: "more.credentialsRow") {
                    SettingsRow(icon: .star, area: .rest, title: Text("more.row.credentials"), showsChevron: true)
                }
            }
        }
    }

    /// The messages she sends clients: quick replies now, templates and channels later.
    private var messagesSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(Text("more.section.messages"))
            ListCard(dividerInset: 72) {
                link(.quickReplies, identifier: "more.quickRepliesRow") {
                    SettingsRow(
                        icon: .chat, area: .messages, title: Text("more.row.quickReplies"),
                        subtitle: Text("more.row.quickReplies.subtitle"), showsChevron: true
                    )
                }
                link(.sendQueueSettings, identifier: "more.sendQueueRow") {
                    SettingsRow(
                        icon: .clock, area: .messages,
                        title: Text(LocalizedStringResource("more.row.sendQueue", defaultValue: "Messages to send")),
                        subtitle: Text(LocalizedStringResource(
                            "more.row.sendQueue.subtitle", defaultValue: "What to suggest, and when"
                        )),
                        showsChevron: true
                    )
                }
            }
        }
    }

    /// Titled with the word she uses for the people she serves, as the tab is. "Import contacts" opens the import
    /// sheet (4.6), the same one as Integrations and the Clients tab (SET-25).
    private var clientsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(Text(verbatim: profile.clientTerm.titlePlural(in: locale)))
            ListCard(dividerInset: 72) {
                // D130: Formulários first (FORMS-A owns its screen), then Ficha e atendimento, Respostas salvas,
                // Etiquetas and Importar clientes, as the approved prototype orders them.
                link(.formTemplates, identifier: "more.formsRow") {
                    SettingsRow(
                        icon: .document, area: .forms, title: Text("more.row.forms"),
                        subtitle: Text("forms.moreRow.subtitle"), badge: formsToSee, showsChevron: true
                    )
                }
                link(.recordTemplate, identifier: "more.recordFieldsRow") {
                    SettingsRow(
                        icon: .sliders, area: .clients, title: Text("more.row.recordFields"),
                        subtitle: Text("more.row.recordFields.subtitle"), showsChevron: true
                    )
                }
                link(.personalization, identifier: "more.personalizationRow") {
                    SettingsRow(
                        icon: .list, area: .clients, title: Text("more.row.personalization"),
                        subtitle: Text("more.row.personalization.subtitle"), showsChevron: true
                    )
                }
                link(.tags, identifier: "more.tagsRow") {
                    SettingsRow(
                        icon: .tag, area: .clients, title: Text("more.row.tags"),
                        subtitle: Text("more.row.tags.subtitle"), showsChevron: true
                    )
                }
                Button { showsImport = true } label: {
                    SettingsRow(
                        icon: .download, area: .clients, title: Text("more.row.import"),
                        subtitle: Text("more.row.import.subtitle"), showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("more.importRow")
            }
        }
    }

    private var accountSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(Text("more.section.account"))
            ListCard(dividerInset: 72) {
                link(.account, identifier: "more.accountRow") {
                    SettingsRow(
                        icon: .user, area: .rest, title: Text("more.row.account"),
                        subtitle: Text("more.row.account.subtitle"), showsChevron: true
                    )
                }
                Button { lock.lockNow() } label: {
                    SettingsRow(icon: .lock, area: .rest, title: Text("more.lockNow"))
                }
                .accessibilityIdentifier("more.lockNowButton")
            }
        }
    }

    // MARK: - Parts

    /// The shared header with More's own spacing (its sections sit in a list with spacing of their own).
    private func sectionHeader(_ title: Text) -> some View {
        SectionHeader(title: title, placement: .inline)
            .padding(.top, Spacing.xs)
            .padding(.bottom, Spacing.row)
    }

    private func link<Label: View>(
        _ route: MoreRoute, identifier: String, @ViewBuilder label: () -> Label
    ) -> some View {
        NavigationLink(value: route, label: label)
            .buttonStyle(.belloRow)
            .accessibilityIdentifier(identifier)
    }

    private var subtitles: SettingsSubtitles {
        SettingsSubtitles(
            profile: profile, bookingSetup: bookingSetup, publishing: publishing, subscription: subscription,
            locale: locale, registrations: registration?.usage
        )
    }

    private var planSubtitle: Text? { subtitles.plan }

    /// "2 to see": answers to her forms she has not seen yet, on any form.
    private var formsToSee: Text? {
        guard let count = formResponses?.newResponses.count, count > 0 else { return nil }
        return Text(FormsWording.toSee(count))
    }

    private var bookingPageSubtitle: Text? { subtitles.bookingPage() }

    /// "Mist · Same as iPhone".
    private var appearanceSubtitle: Text {
        Text(AppearanceRule.summary(background: background, lightDark: lightDark, locale: locale))
    }

    private var availabilitySubtitle: Text? { subtitles.availability }
}

#if DEBUG
#Preview {
    let keys = KeyManager()
    NavigationStack { MoreView() }
        .environment(ProfileService(vault: VaultService(repository: nil)))
        .environment(AppLockService(keyManager: keys))
        .environment(BookingSetupService(vault: VaultService(repository: nil)))
        .environment(SubscriptionService.preview())
        .environment(RecoveryKeyService(keyManager: keys))
        .environment(PublishingService.preview)
        .environment(MainNavigation())
        .environment(ClientRegistrationService(vault: VaultService(repository: nil)))
}
#endif
