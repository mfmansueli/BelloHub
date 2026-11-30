//
//  MoreView.swift
//  BelloHub
//

import SwiftUI

/// 2.5 More. Her profile card (which opens her account), then her business (services, products, booking page,
/// availability, credentials, team), the tags, record fields and forms of her clients, her messages, her preferences
/// (plan, notifications, integrations, privacy, help) and the lock. Sign out and delete account live in Account
/// (7.1). Rows that open a screen are `NavigationLink`s on the typed `MoreRoute`; the stack and its destinations
/// belong to `MoreTab`.
struct MoreView: View {
    @Environment(ProfileService.self) private var profile
    @Environment(AppLockService.self) private var lock
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(PublishingService.self) private var publishing
    @Environment(MainNavigation.self) private var navigation
    @Environment(\.locale) private var locale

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
        .background(Palette.bg)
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

    /// Her photo is the circle itself (`EditablePhotoAvatar`, as in Quick access); the rest of the card opens her
    /// account (7.1). While iCloud is full, the same line as in Quick access opens Privacy and security (HOME-2).
    private var profileCard: some View {
        HeroCard {
            VStack(alignment: .leading, spacing: Spacing.row) {
                HStack(spacing: Spacing.md) {
                    EditablePhotoAvatar(
                        name: name, ownerID: profile.profile?.id, size: 64, identifier: "more.profileCard.photo",
                        prefersFrontCamera: true
                    )
                    profileLink
                }
                ICloudFullLine(identifier: "more.profileCard.iCloudFull") { navigation.openMore([.privacy]) }
            }
        }
    }

    private var profileLink: some View {
        NavigationLink(value: MoreRoute.account) {
            HStack(spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: name).font(Typography.subtitle).foregroundStyle(HeroPalette.ink)
                    if !subtitle.isEmpty {
                        Text(spoken: subtitle, locale: locale).font(Typography.meta)
                            .foregroundStyle(HeroPalette.ink2)
                    }
                    Text("more.profileCard.open").font(Typography.metaStrong).foregroundStyle(HeroPalette.ink2)
                }
                Spacer(minLength: 0)
                Image(icon: .forward)
                    .iconFont(14, weight: .semibold)
                    .foregroundStyle(HeroPalette.ink2)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("more.profileCard")
    }

    /// Her plan, notifications, integrations, privacy and help (S10). The AI settings row (7.5) is hidden until the
    /// assistant ships in wave 6 (D69, D83): it only said "Not available yet". `MoreRoute.aiSettings` and
    /// `AISettingsView` stay for then, as the Team row's do.
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(Text("more.section.preferences"))
            ListCard(dividerInset: 72) {
                link(.plan, identifier: "more.planRow") {
                    SettingsRow(
                        icon: .star, tint: .rose, title: Text("more.row.plan"), subtitle: planSubtitle,
                        showsChevron: true
                    )
                }
                link(.notifications, identifier: "more.notificationsRow") {
                    SettingsRow(icon: .bell, tint: .peach, title: Text("more.row.notifications"), showsChevron: true)
                }
                link(.integrations, identifier: "more.integrationsRow") {
                    SettingsRow(icon: .link, tint: .sage, title: Text("more.row.integrations"), showsChevron: true)
                }
                link(.privacy, identifier: "more.privacyRow") {
                    SettingsRow(icon: .shield, tint: .sage, title: Text("more.row.privacy"), showsChevron: true)
                }
                link(.help, identifier: "more.helpRow") {
                    SettingsRow(icon: .help, tint: .neutral, title: Text("more.row.help"), showsChevron: true)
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
                    SettingsRow(icon: .scissors, tint: .rose, title: Text("more.row.services"), showsChevron: true)
                }
                link(.products, identifier: "more.productsRow") {
                    SettingsRow(icon: .box, tint: .peach, title: Text("more.row.products"), showsChevron: true)
                }
                link(.bookingPage, identifier: "more.bookingPageRow") {
                    SettingsRow(
                        icon: .globe, tint: .sage, title: Text("more.row.bookingPage"),
                        subtitle: bookingPageSubtitle, showsChevron: true
                    )
                }
                link(.availability, identifier: "more.availabilityRow") {
                    SettingsRow(
                        icon: .clock, tint: .sage, title: Text("more.row.availability"),
                        subtitle: availabilitySubtitle, showsChevron: true
                    )
                }
                link(.credentials, identifier: "more.credentialsRow") {
                    SettingsRow(icon: .star, tint: .rose, title: Text("more.row.credentials"), showsChevron: true)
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
                    SettingsRow(icon: .chat, tint: .sage, title: Text("more.row.quickReplies"), showsChevron: true)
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
                        icon: .document, tint: .peach, title: Text("more.row.forms"),
                        subtitle: Text("more.row.forms.subtitle"), showsChevron: true
                    )
                }
                link(.recordTemplate, identifier: "more.recordFieldsRow") {
                    SettingsRow(
                        icon: .sliders, tint: .sage, title: Text("more.row.recordFields"),
                        subtitle: recordFieldsSubtitle, showsChevron: true
                    )
                }
                link(.personalization, identifier: "more.personalizationRow") {
                    SettingsRow(
                        icon: .list, tint: .peach, title: Text("more.row.personalization"),
                        subtitle: Text("more.row.personalization.subtitle"), showsChevron: true
                    )
                }
                link(.tags, identifier: "more.tagsRow") {
                    SettingsRow(
                        icon: .tag, tint: .rose, title: Text("more.row.tags"), subtitle: tagsSubtitle,
                        showsChevron: true
                    )
                }
                Button { showsImport = true } label: {
                    SettingsRow(
                        icon: .download, tint: .peach, title: Text("more.row.import"),
                        subtitle: Text("more.row.import.subtitle"), showsChevron: true
                    )
                }
                .buttonStyle(.plain)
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
                        icon: .user, tint: .neutral, title: Text("more.row.account"),
                        subtitle: Text("more.row.account.subtitle"), showsChevron: true
                    )
                }
                Button { lock.lockNow() } label: {
                    SettingsRow(icon: .lock, tint: .neutral, title: Text("more.lockNow"))
                }
                .accessibilityIdentifier("more.lockNowButton")
            }
        }
    }

    // MARK: - Parts

    /// The same look as `SectionHeader`, for a title that is already a `Text` (the client term is not a catalog key).
    private func sectionHeader(_ title: Text) -> some View {
        title
            .font(Typography.section)
            .foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, Spacing.xs)
            .padding(.bottom, Spacing.row)
    }

    private func link<Label: View>(
        _ route: MoreRoute, identifier: String, @ViewBuilder label: () -> Label
    ) -> some View {
        NavigationLink(value: route, label: label)
            .buttonStyle(.plain)
            .accessibilityIdentifier(identifier)
    }

    private var subtitles: SettingsSubtitles {
        SettingsSubtitles(
            profile: profile, bookingSetup: bookingSetup, publishing: publishing, subscription: subscription,
            locale: locale, registrations: registration?.usage
        )
    }

    private var planSubtitle: Text? { subtitles.plan }

    private var summary: MoreSummary {
        MoreSummary(tags: profile.tags, template: profile.template, professions: profile.profile?.professions ?? [])
    }

    private var tagsSubtitle: Text {
        Text(spoken: LocalizedStringResource(
            "more.row.tags.count", defaultValue: "\(summary.tagCount) tags"
        ), locale: locale)
    }

    /// "2 campos da ficha · 7 do atendimento" (D130): her client fields and the visit fields in use.
    private var recordFieldsSubtitle: Text? {
        guard let on = summary.fieldsOn else { return nil }
        return Text(spoken: LocalizedStringResource(
            "more.row.recordFields.split", defaultValue: "\(summary.clientFields) on the record · \(on) at visits"
        ), locale: locale)
    }

    private var bookingPageSubtitle: Text? { subtitles.bookingPage() }

    private var availabilitySubtitle: Text? { subtitles.availability }

    private var name: String { subtitles.name }

    private var subtitle: String { subtitles.headline }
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
