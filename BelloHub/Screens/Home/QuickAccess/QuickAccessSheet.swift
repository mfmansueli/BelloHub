//
//  QuickAccessSheet.swift
//  BelloHub
//

import SwiftUI

/// Opens from her avatar on Home: her profile, her booking link ready to copy or share, and the settings that keep the
/// business running (booking page, services, hours, products, record fields, plan, notifications, language), then
/// Lock now and All settings. A row closes the sheet and opens the same screen as in More, on the More tab: one screen
/// per setting, so nothing here can drift from More. Under her profile, Add photo or Change photo (and Remove photo
/// when she has one) set the photo in her avatar (PHOTO-1); it stays in her vault and never reaches her booking page.
struct QuickAccessSheet: View {
    @State private var viewModel = QuickAccessViewModel()
    @State private var photoAction: AvatarPhotoAction?

    @Environment(ProfileService.self) private var profile
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(PublishingService.self) private var publishing
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(AppLockService.self) private var lock
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?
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
                    VStack(spacing: Spacing.sm) {
                        profileCard
                        photoRows
                    }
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

    private var profileCard: some View {
        Button { open([.account]) } label: {
            HStack(spacing: Spacing.md) {
                PhotoAvatar(name: subtitles.name, ownerID: profile.profile?.id, size: 64)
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
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("home.quickAccess.profile")
    }

    /// Her own photo: a menu to choose or take one, and Remove beside it when there is one. Hidden until her profile
    /// exists, since the photo belongs to it.
    @ViewBuilder
    private var photoRows: some View {
        if let ownerID = profile.profile?.id, let photos {
            let hasPhoto = photos.hasPhoto(ownerID)
            ListCard(dividerInset: 72) {
                Menu {
                    AvatarPhotoMenuItems(
                        hasPhoto: hasPhoto, identifierPrefix: "home.quickAccess.photo", includesRemove: false
                    ) { photoAction = $0 }
                } label: {
                    let title: LocalizedStringKey = hasPhoto ? "avatarPhoto.change" : "avatarPhoto.add"
                    MoreRow(icon: .camera, tint: .rose, title: Text(title))
                }
                .buttonStyle(.plain)
                .disabled(photos.isSaving(ownerID))
                .accessibilityIdentifier("home.quickAccess.photo")
                if hasPhoto {
                    Button { photoAction = .remove } label: {
                        MoreRow(icon: .trash, tint: .neutral, title: Text("avatarPhoto.remove"))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("home.quickAccess.photo.remove")
                }
            }
            .avatarPhotoPicker(ownerID: ownerID, prefersFrontCamera: true, action: $photoAction)
        }
    }

    /// The same card as on the booking page settings: the link, what it does right now, Copy and Share.
    @ViewBuilder
    private var linkCard: some View {
        if viewModel.loadFailed {
            ErrorNotice(
                message: String(interface: LocalizedStringResource(
                    "quickAccess.loadError", defaultValue: "Your booking page could not be read."
                )),
                actionTitle: "scheduling.tryAgain"
            ) { viewModel.load(bookingSetup, timeZoneID: timeZoneID) }
            .accessibilityIdentifier("home.quickAccess.loadError")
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
                        MoreRow(
                            icon: icon(of: item), tint: tint(of: item), title: Text(title(of: item)),
                            subtitle: subtitle(of: item), showsChevron: true
                        )
                    }
                    .buttonStyle(.plain)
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
                MoreRow(icon: .lock, tint: .neutral, title: Text("more.lockNow"))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.quickAccess.lockNow")
            Button { open([]) } label: {
                MoreRow(icon: .sliders, tint: .neutral, title: Text("quickAccess.allSettings"), showsChevron: true)
            }
            .buttonStyle(.plain)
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

    private func tint(of item: QuickAccessItem) -> MoreRow.Tint {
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

    /// "Book with Maria", in the language of her messages, as the booking page settings share it.
    private var shareMessage: String {
        let localization = profile.profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en
        let name = profile.profile?.displayName ?? ""
        return ShareTexts(
            localization: localization, professionalName: name.split(separator: " ").first.map(String.init) ?? name,
            displayLink: link?.display ?? ""
        ).shareMessage
    }

    // MARK: - Navigation

    /// Closes the sheet and opens `path` on the More tab; an empty path opens More itself.
    private func open(_ path: [MoreRoute]) {
        dismiss()
        guard let navigation else { return }
        navigation.morePath = path
        navigation.selection = .more
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: nil)
    Color.clear.sheet(isPresented: .constant(true)) { QuickAccessSheet() }
        .environment(ProfileService(vault: vault))
        .environment(BookingSetupService(vault: vault))
        .environment(PublishingService.preview)
        .environment(SubscriptionService.preview())
        .environment(AppLockService(keyManager: KeyManager()))
        .environment(MainNavigation())
}
#endif
