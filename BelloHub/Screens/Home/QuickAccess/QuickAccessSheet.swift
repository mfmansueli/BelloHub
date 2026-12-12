//
//  QuickAccessSheet.swift
//  BelloHub
//

import SwiftUI

/// Opens from her avatar on Home (MR-M5): her profile, her booking link ready to copy or share, and the settings that
/// keep the business running (booking page, services, hours, what to record, plan, notifications, language), then Lock
/// now and All settings. The rows are More's (`SettingsItem`): the same icons and status lines. A row closes the sheet
/// and opens the same screen as in More, on the More tab: one screen per setting, so nothing here can drift from More.
/// The whole profile card opens Account, where the photo menu lives (M3).
struct QuickAccessSheet: View {
    @State private var viewModel = QuickAccessViewModel()

    @Environment(ProfileService.self) private var profile
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(PublishingService.self) private var publishing
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(AppLockService.self) private var lock
    @Environment(NotificationSettingsService.self) private var notifications: NotificationSettingsService?
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private var subtitles: SettingsSubtitles {
        SettingsSubtitles(
            profile: profile, bookingSetup: bookingSetup, publishing: publishing, subscription: subscription,
            locale: locale, notifications: notifications, lock: lock
        )
    }

    /// Her booking link; nil until she chose an address.
    private var link: BookingLink? {
        bookingSetup.setup.slug.map { BookingLink(slug: $0, baseURL: BookingLink.defaultBaseURL) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                profileHeader
                linkCard
                section("more.section.business", items: SettingsItem.quickAccessBusiness)
                section("more.section.preferences", items: SettingsItem.quickAccessPreferences)
                footer
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .pinnedHeader {
            SheetHeader(
                title: "quickAccess.title", closeLabel: "common.close",
                closeIdentifier: "home.quickAccess.closeButton", onClose: { dismiss() }
            )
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

    /// The same header as on More: the whole card opens Account.
    private var profileHeader: some View {
        ProfileHeader(
            subtitles: subtitles, identifierPrefix: "home.quickAccess",
            doorIdentifier: "home.quickAccess.profile", onOpenPrivacy: { open([.privacy]) },
            door: { label in Button { open([.account]) } label: { label } }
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
            onGoOnline: goOnline, missingCount: publishing.missingMinimums.count,
            onSeeMissing: { openMissing(warns: false) },
            formatters: Formatters(locale: locale, timeZone: bookingSetup.availability.timeZone, currencyCode: "EUR"),
            chooseAddress: {
                Button { open([.bookingPage]) } label: { Text("bookingSettings.link.noAddress") }
            }
        )
    }

    /// The same Go online as Booking page (D261): with something missing it publishes nothing and shows the list, on
    /// Booking page, where each missing row opens what fixes it.
    private func goOnline() {
        if publishing.missingMinimums.isEmpty {
            viewModel.goOnline(publishing, toasts: toasts)
        } else {
            openMissing(warns: true)
        }
    }

    private func openMissing(warns: Bool) {
        navigation?.bookingPageReveal = MissingReveal(warns: warns)
        open([.bookingPage])
    }

    private func section(_ sectionTitle: LocalizedStringKey, items: [SettingsItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: sectionTitle)
            ListCard(dividerInset: 72) {
                ForEach(items) { item in
                    Button { open(item.path ?? []) } label: {
                        SettingsRow(
                            icon: item.icon, area: item.area, title: Text(item.title),
                            subtitle: subtitles.status(of: item), showsChevron: true
                        )
                    }
                    .buttonStyle(.belloRow)
                    .accessibilityIdentifier(item.quickAccessIdentifier)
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
                SettingsRow(icon: .lock, area: .rest, title: Text("more.lockNow"))
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("home.quickAccess.lockNow")
            Button { open([]) } label: {
                SettingsRow(icon: .sliders, area: .rest, title: Text("quickAccess.allSettings"), showsChevron: true)
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("home.quickAccess.allSettings")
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
