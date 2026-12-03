//
//  QuickAccessSheet.swift
//  BelloHub
//

import SwiftUI

/// Opens from her avatar on Home: her profile, her booking link ready to copy or share, and the settings that keep the
/// business running (booking page, services, hours, products, record fields, plan, notifications, language), then
/// Lock now and All settings. A row closes the sheet and opens the same screen as in More, on the More tab: one screen
/// per setting, so nothing here can drift from More. Her avatar opens the photo menu (PHOTO-1); that photo also shows
/// on her booking page while "Show my photo on my booking page" is on (D109; Account says so under its circle).
struct QuickAccessSheet: View {
    @State private var viewModel = QuickAccessViewModel()

    @Environment(ProfileService.self) private var profile
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(PublishingService.self) private var publishing
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(AppLockService.self) private var lock
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private var subtitles: SettingsSubtitles {
        SettingsSubtitles(
            profile: profile, bookingSetup: bookingSetup, publishing: publishing, subscription: subscription,
            locale: locale
        )
    }

    /// Her booking link; nil until she chose an address.
    private var link: BookingLink? {
        bookingSetup.setup.slug.map { BookingLink(slug: $0, baseURL: BookingLink.defaultBaseURL) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SheetHeader(
                    title: "quickAccess.title", closeLabel: "common.close",
                    closeIdentifier: "home.quickAccess.closeButton", onClose: { dismiss() }
                )
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    profileCard
                    linkCard
                    section("more.section.business", items: QuickAccessItem.business)
                    section("more.section.preferences", items: QuickAccessItem.preferences)
                    footer
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.lg)
                .padding(.bottom, Spacing.xl)
            }
        }
        .background(Palette.bg)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        // A failed publish asks to try again here, over the sheet (TS-04).
        .toastHost(inPresentation: true)
        // Her link and hours; a failed read says so over the card (I40), not as a card that invites her to choose an
        // address she already has.
        .task { await viewModel.loadAsync(bookingSetup, timeZoneID: timeZoneID) }
    }

    private var timeZoneID: String { profile.profile?.timeZoneID ?? TimeZone.current.identifier }

    // MARK: - Parts

    /// Her photo is the circle itself (owner, 2026-11-28): a tap opens the photo menu; the rest opens Account. While
    /// iCloud is full, the line under her name says so and opens Privacy and security (HOME-2).
    private var profileCard: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            profileRow
            ICloudFullLine(identifier: "home.quickAccess.iCloudFull") { open([.privacy]) }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
    }

    private var profileRow: some View {
        HStack(spacing: Spacing.md) {
            avatarMenu
            Button { open([.account]) } label: {
                HStack(spacing: Spacing.md) {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(verbatim: subtitles.name).font(Typography.subtitle).foregroundStyle(Palette.ink)
                        if !subtitles.headline.isEmpty {
                            Text(spoken: subtitles.headline, locale: locale).font(Typography.meta)
                                .foregroundStyle(Palette.ink2)
                        }
                        Text("more.profileCard.open").font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                    }
                    Spacer(minLength: 0)
                    Image(icon: .forward)
                        .iconFont(14, weight: .semibold)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("home.quickAccess.profile")
        }
    }

    private var avatarMenu: some View {
        EditablePhotoAvatar(
            name: subtitles.name, ownerID: profile.profile?.id, size: 64, identifier: "home.quickAccess.photo",
            prefersFrontCamera: true
        )
    }

    /// The same card as on the booking page settings: the link, what it does right now, Copy and Share.
    @ViewBuilder
    private var linkCard: some View {
        if viewModel.loadFailed {
            // D125: a retry that blocks nothing (the card below still shows), so an action line in the failure tone.
            ActionLine(
                text: Text(spoken: LocalizedStringResource(
                    "quickAccess.loadError", defaultValue: "Your booking page could not be read."
                ), locale: locale),
                tone: .attention, actionTitle: Text("scheduling.tryAgain"), identifier: "home.quickAccess.loadError"
            ) { viewModel.load(bookingSetup, timeZoneID: timeZoneID) }
        }
        BookingLinkCard(
            link: link, shareMessage: shareMessage, isCopied: viewModel.copiedLink, state: publishing.state,
            onCopy: { if let link { viewModel.copy(link, toasts: toasts) } },
            onGoOnline: { viewModel.goOnline(publishing, toasts: toasts) },
            chooseAddress: {
                Button { open(QuickAccessItem.bookingPage.path) } label: { Text("bookingSettings.link.noAddress") }
            }
        )
    }

    private func section(_ sectionTitle: LocalizedStringKey, items: [QuickAccessItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: sectionTitle)
            ListCard(dividerInset: 72) {
                ForEach(items) { item in
                    Button { open(item.path) } label: {
                        SettingsRow(
                            icon: icon(of: item), tint: tint(of: item), title: Text(title(of: item)),
                            subtitle: subtitle(of: item), showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityIdentifier(item.identifier)
                }
            }
        }
    }

    private var footer: some View {
        ListCard(dividerInset: 72) {
            Button {
                dismiss()
                lock.lockNow()
            } label: {
                SettingsRow(icon: .lock, tint: .neutral, title: Text("more.lockNow"))
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("home.quickAccess.lockNow")
            Button { open([]) } label: {
                SettingsRow(icon: .sliders, tint: .neutral, title: Text("quickAccess.allSettings"), showsChevron: true)
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("home.quickAccess.allSettings")
        }
    }

    // MARK: - Rows

    private func icon(of item: QuickAccessItem) -> Icon {
        switch item {
        case .bookingPage: .globe
        case .services: .scissors
        case .availability: .clock
        case .products: .box
        case .recordFields: .sliders
        case .plan: .star
        case .notifications: .bell
        case .languageRegion: .globe
        }
    }

    private func tint(of item: QuickAccessItem) -> IconTile.Tint {
        switch item {
        case .services, .plan: .rose
        case .bookingPage, .availability, .recordFields, .languageRegion: .sage
        case .products, .notifications: .peach
        }
    }

    private func title(of item: QuickAccessItem) -> LocalizedStringKey {
        switch item {
        case .bookingPage: "more.row.bookingPage"
        case .services: "more.row.services"
        case .availability: "more.row.availability"
        case .products: "more.row.products"
        case .recordFields: "more.row.recordFields"
        case .plan: "more.row.plan"
        case .notifications: "more.row.notifications"
        case .languageRegion: "account.row.languageRegion"
        }
    }

    private func subtitle(of item: QuickAccessItem) -> Text? {
        switch item {
        case .bookingPage: subtitles.bookingPage()
        case .availability: subtitles.availability
        case .plan: subtitles.plan
        default: nil
        }
    }

    /// What goes with the link, in the language of her messages, as the booking page settings share it.
    private var shareMessage: String {
        ShareTexts(profile: profile.profile, link: link).shareMessage
    }

    // MARK: - Navigation

    /// Closes the sheet and opens `path` on the More tab; an empty path opens More itself.
    private func open(_ path: [MoreRoute]) {
        dismiss()
        navigation?.openMore(path)
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: nil)
    Color.clear.belloSheet(isPresented: .constant(true)) { QuickAccessSheet() }
        .environment(ProfileService(vault: vault))
        .environment(BookingSetupService(vault: vault))
        .environment(PublishingService.preview)
        .environment(SubscriptionService.preview())
        .environment(AppLockService(keyManager: KeyManager()))
        .environment(MainNavigation())
}
#endif
