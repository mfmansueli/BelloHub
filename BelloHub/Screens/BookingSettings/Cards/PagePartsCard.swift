//
//  PagePartsCard.swift
//  BelloHub
//

import SwiftUI

/// The parts of "On your page" that are not required to go online (MR-BB3, D286): her photo, her training (MR-T1: it
/// lives here now), the WhatsApp button edited in place (BB4) and the other ways to share (B6). The required ones are
/// the readiness rows above. The photo row carries its tile and a preview of what the page shows, her photo or her
/// initials (MR-BB3, FD-32).
struct PagePartsCard<ShareLink: View>: View {
    let viewModel: BookingSettingsViewModel
    let signInPhone: String?
    var whatsAppFocus = 0
    @ViewBuilder let shareLink: () -> ShareLink

    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        ListCard(dividerInset: 72) {
            ToggleRow(
                title: LocalizedStringResource("bookingSettings.photo.title").resolved(in: locale),
                subtitle: LocalizedStringResource(
                    viewModel.setup.page.showsPhoto ? "bookingSettings.photo.subtitle" : "bookingSettings.photo.none"
                ).resolved(in: locale),
                isOn: Binding(get: { viewModel.setup.page.showsPhoto }, set: viewModel.setShowsPhoto),
                identifier: "bookingSettings.photoSwitch",
                tile: IconTile(icon: .image, area: .clients),
                accessory: AnyView(PhotoAvatar(name: avatarName, ownerID: profile?.profile?.id, size: 36))
            )
            NavigationLink { CredentialsView() } label: {
                SettingsRow(
                    icon: .star, area: .rest, title: Text("bookingSettings.thumbnail.training"),
                    subtitle: trainingText, showsChevron: true
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("bookingSettings.trainingRow")
            WhatsAppPartRow(viewModel: viewModel, signInPhone: signInPhone, focusSignal: whatsAppFocus)
            NavigationLink { shareLink() } label: {
                SettingsRow(
                    icon: .qr, area: .agenda, title: Text("bookingSettings.moreWays"),
                    subtitle: Text("bookingSettings.moreWays.subtitle"), showsChevron: true
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("bookingSettings.shareRow")
        }
    }

    /// The name her initials come from, as the page's own header takes it.
    private var avatarName: String {
        ReadinessChecklist.shownName(displayName: viewModel.displayName, businessName: viewModel.businessName) ?? ""
    }

    /// "Brow design, Brow Academy, 2023 · +2", or "Not added yet".
    private var trainingText: Text {
        guard let line = PageThumbnail.trainingLine(viewModel.trainings, locale: locale) else {
            return Text("credentials.registration.none")
        }
        return Text(verbatim: line)
    }
}
