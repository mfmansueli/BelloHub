//
//  ProfileHeader.swift
//  BelloHub
//

import SwiftUI

/// Her name with her face: on the dark card of More (the approved one, D158) and, with no card, on top of Quick access.
/// The circle is her photo and opens its menu; the rest (`door`) opens her account, and VoiceOver hears so. While
/// iCloud is full, the line under her name opens Privacy and security (HOME-2).
struct ProfileHeader<Door: View>: View {
    let subtitles: SettingsSubtitles
    /// Of the photo (`.photo`) and of the iCloud line (`.iCloudFull`).
    let identifierPrefix: String
    let doorIdentifier: String
    /// Stands on the dark card, as on More.
    var isOnHero = false
    let onOpenPrivacy: () -> Void
    /// The link or the button that opens her account, around the words it is given.
    @ViewBuilder let door: (ProfileHeaderLabel) -> Door

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            HStack(spacing: Spacing.md) {
                EditablePhotoAvatar(
                    name: subtitles.name, ownerID: subtitles.profile.profile?.id, size: 64,
                    identifier: "\(identifierPrefix).photo", prefersFrontCamera: true
                )
                door(ProfileHeaderLabel(name: subtitles.name, headline: subtitles.headline, isOnHero: isOnHero))
                    .buttonStyle(.belloRow)
                    .accessibilityElement(children: .combine)
                    // On the card the words are written, and read with the rest.
                    .accessibilityHint(isOnHero ? Text(verbatim: "") : Text("more.profileCard.open"))
                    .accessibilityIdentifier(doorIdentifier)
            }
            ICloudFullLine(identifier: "\(identifierPrefix).iCloudFull", onOpen: onOpenPrivacy)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: nil)
    let profile = ProfileService(vault: vault)
    NavigationStack {
        ProfileHeader(
            subtitles: SettingsSubtitles(
                profile: profile, bookingSetup: BookingSetupService(vault: vault), publishing: .preview,
                subscription: nil, locale: Locale(identifier: "en")
            ),
            identifierPrefix: "preview", doorIdentifier: "preview.door", onOpenPrivacy: {},
            door: { label in Button {} label: { label } }
        )
        .padding()
        .background(Palette.bg)
    }
    .environment(profile)
}
#endif
