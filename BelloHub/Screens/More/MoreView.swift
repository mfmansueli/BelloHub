//
//  MoreView.swift
//  BelloHub
//

import SwiftUI

/// 2.5 More, on the mist (More canvas M1–M2b, D322): the dark card with her name and face, which opens her account (one
/// tap, one action: the photo menu lives in Account, M3), then four groups: her business (booking page, services,
/// availability), her clients (forms, what to record, tags, import), her messages and her preferences, each row with
/// its own icon, its area's color and a status line in plain words (`SettingsItem`, `SettingsSubtitles`). Lock now
/// sits alone at the end: it is used in a hurry. Rows that open a screen are `NavigationLink`s on the typed
/// `MoreRoute`; the stack and its destinations belong to `MoreTab`.
struct MoreView: View {
    @State private var viewModel = MoreViewModel()

    @Environment(ProfileService.self) private var profile
    @Environment(AppLockService.self) private var lock
    /// Her devices, for "· 3 devices" on the Privacy row (K15); optional so previews without it still build.
    @Environment(DeviceApprovalService.self) private var devices: DeviceApprovalService?
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @Environment(PublishingService.self) private var publishing
    @Environment(MainNavigation.self) private var navigation
    @Environment(FormResponseService.self) private var formResponses: FormResponseService?
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(NotificationSettingsService.self) private var notifications: NotificationSettingsService?
    @Environment(CalendarIntegrationService.self) private var calendar: CalendarIntegrationService?
    @Environment(\.locale) private var locale

    /// Her Appearance choices (D174), for the line under its row.
    @AppStorage(DefaultsKey.appearanceBackground) private var background = BackgroundChoice.standard
    @AppStorage(DefaultsKey.appearanceLightDark) private var lightDark = LightDarkChoice.standard

    /// The import sheet of 4.6: a task over More, not a screen (MR-C7).
    @State private var showsImport = false

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                profileCard
                ForEach(SettingsItem.Group.allCases, id: \.self) { group in
                    section(group)
                }
                lockNow
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .screenMist()
        .navigationTitle(Text("main.tab.more"))
        .toolbarTitleDisplayMode(.inlineLarge)
        // Her booking page and hours show under their rows; a failed read leaves the rows without a subtitle.
        .task { try? await bookingSetup.load(timeZoneID: profile.profile?.timeZoneID ?? TimeZone.current.identifier) }
        .task { await registration?.refreshUsage() }
        .task { await viewModel.load(vault?.repository) }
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

    /// Her name with her face on the dark card (`ProfileHeader`); the whole card opens her account (7.1).
    private var profileCard: some View {
        HeroCard {
            ProfileHeader(
                subtitles: subtitles, identifierPrefix: "more.profileCard", doorIdentifier: "more.profileCard",
                isOnHero: true, onOpenPrivacy: { navigation.openMore([.privacy]) },
                door: { label in NavigationLink(value: MoreRoute.account) { label } }
            )
        }
    }

    /// One group of rows under its header; the clients' group is titled with the word she uses for them, as the tab
    /// is. The AI settings and Team rows stay hidden until they ship (D69, D83, D62-13).
    private func section(_ group: SettingsItem.Group) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader(title(of: group))
            ListCard(dividerInset: 72) {
                ForEach(SettingsItem.items(in: group)) { item in
                    row(item)
                }
            }
        }
    }

    @ViewBuilder
    private func row(_ item: SettingsItem) -> some View {
        let label = SettingsRow(
            icon: item.icon, area: item.area, title: Text(item.title), subtitle: status(of: item),
            badge: item == .forms ? formsToSee : nil, showsChevron: true
        )
        if let route = item.path?.first {
            NavigationLink(value: route) { label }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier(item.moreIdentifier)
        } else {
            Button { showsImport = true } label: { label }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier(item.moreIdentifier)
        }
    }

    /// Alone at the end, an action (a lock, no arrow): used in a hurry, before handing the iPhone to someone.
    private var lockNow: some View {
        ListCard(dividerInset: 72) {
            Button { lock.lockNow() } label: {
                SettingsRow(icon: .lock, area: .rest, title: Text("more.lockNow"))
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("more.lockNowButton")
        }
    }

    // MARK: - Parts

    /// The shared header with More's own spacing (its sections sit in a list with spacing of their own).
    private func sectionHeader(_ title: Text) -> some View {
        SectionHeader(title: title, placement: .inline)
            .padding(.top, Spacing.xs)
            .padding(.bottom, Spacing.row)
    }

    private func title(of group: SettingsItem.Group) -> Text {
        switch group {
        case .business: Text("more.section.business")
        case .clients: Text(verbatim: profile.clientTerm.titlePlural(in: locale))
        case .messages: Text("more.section.messages")
        case .preferences: Text("more.section.preferences")
        }
    }

    private var subtitles: SettingsSubtitles {
        SettingsSubtitles(
            profile: profile, bookingSetup: bookingSetup, publishing: publishing, subscription: subscription,
            locale: locale, registrations: registration?.usage, services: viewModel.services,
            notifications: notifications, calendar: calendar, lock: lock, deviceCount: devices?.devices.count
        )
    }

    private func status(of item: SettingsItem) -> Text? {
        item == .appearance
            ? Text(AppearanceRule.summary(background: background, lightDark: lightDark, locale: locale))
            : subtitles.status(of: item)
    }

    /// "2 to see": answers to her forms she has not seen yet, on any form.
    private var formsToSee: Text? {
        guard let count = formResponses?.newResponses.count, count > 0 else { return nil }
        return Text(FormsWording.toSee(count))
    }
}

#if DEBUG
#Preview {
    let keys = KeyManager()
    NavigationStack { MoreView() }
        .environment(ProfileService(vault: VaultService(repository: nil)))
        .environment(AppLockService(keyManager: keys))
        .environment(BookingSetupService(vault: VaultService(repository: nil)))
        .environment(SubscriptionService.preview())
        .environment(PublishingService.preview)
        .environment(MainNavigation())
        .environment(ClientRegistrationService(vault: VaultService(repository: nil)))
}
#endif
