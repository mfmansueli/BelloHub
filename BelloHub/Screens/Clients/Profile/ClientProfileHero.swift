//
//  ClientProfileHero.swift
//  BelloHub
//

import SwiftUI

/// The one memorable card of the client record: her avatar, name and contact, the labels the vault gives her (tags,
/// "cancels often", no-shows, "online booking stopped") and three small actions: message, call and edit. Call needs a
/// phone number; Message is always there, since its sheet can share the text another way and says so (CLI-21). The
/// chips that lead somewhere act (CLI-07): the no-shows open their history, "Online booking stopped" and "Archived"
/// open Edit, where both are switched back. The avatar is 100 pt (PHOTO-1): with a photo, a tap opens it full screen
/// with the system zoom, and the camera badge changes or removes it; without one, a tap on either adds one.
struct ClientProfileHero: View {
    let client: Client
    let chips: [ClientProfileChip]
    let canCall: Bool
    let canMessage: Bool
    let onCall: () -> Void
    let onMessage: () -> Void
    let onEdit: () -> Void

    @State private var photoAction: AvatarPhotoAction?
    @State private var showsPhoto = false
    @Namespace private var photoTransition
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    private var hasPhoto: Bool { photos?.hasPhoto(client.id) ?? false }

    var body: some View {
        HeroCard {
            VStack(alignment: .leading, spacing: Spacing.md) {
                // Stacked at the accessibility sizes, where side by side would squeeze the name.
                let layout = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.md))
                    : AnyLayout(HStackLayout(spacing: Spacing.md))
                layout {
                    avatar
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(verbatim: client.name)
                            .font(Typography.title)
                            .foregroundStyle(HeroPalette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityIdentifier("clientProfile.name")
                        contact
                    }
                }
                if !chips.isEmpty {
                    FlowLayout {
                        ForEach(chips, id: \.self) { chip in chipView(chip) }
                    }
                }
                actions
            }
        }
    }

    // MARK: - Photo

    private var avatar: some View {
        avatarControl
            .avatarPhotoPicker(ownerID: client.id, action: $photoAction)
    }

    /// With a photo: the circle opens it and the badge is its own menu (two controls, two names for VoiceOver).
    /// Without one: one menu, the badge only drawn on it.
    @ViewBuilder
    private var avatarControl: some View {
        if hasPhoto {
            Button { showsPhoto = true } label: { circle }
                .buttonStyle(.plain)
                .matchedTransitionSource(id: client.id, in: photoTransition)
                .accessibilityLabel(Text("avatarPhoto.open"))
                .accessibilityIdentifier("clientProfile.photo")
                .overlay(alignment: .bottomTrailing) {
                    Menu { menuItems } label: { badge }
                        .accessibilityLabel(Text("avatarPhoto.change"))
                        .accessibilityIdentifier("clientProfile.photoMenu")
                }
                .fullScreenCover(isPresented: $showsPhoto) {
                    AvatarPhotoViewer(ownerID: client.id, name: client.name)
                        .navigationTransition(.zoom(sourceID: client.id, in: photoTransition))
                }
        } else {
            Menu { menuItems } label: { circle.overlay(alignment: .bottomTrailing) { badge } }
                .accessibilityLabel(Text("avatarPhoto.add"))
                .accessibilityIdentifier("clientProfile.photoMenu")
        }
    }

    private var circle: some View {
        PhotoAvatar(name: client.name, ownerID: client.id, size: 100)
            .fixedAvatarText()
            .overlay {
                if photos?.isSaving(client.id) == true { ProgressView().tint(HeroPalette.ink) }
            }
    }

    private var menuItems: some View {
        AvatarPhotoMenuItems(hasPhoto: hasPhoto, identifierPrefix: "clientProfile.photoMenu") { photoAction = $0 }
    }

    /// A camera on the circle's edge; the touch area is the full 44 pt around it.
    private var badge: some View {
        Image(icon: .camera)
            .iconFont(13, weight: .semibold)
            .foregroundStyle(HeroPalette.ink)
            .frame(width: 30, height: 30)
            .background(HeroPalette.raised, in: Circle())
            .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
            .contentShape(Rectangle())
            .accessibilityHidden(true)
    }

    // MARK: - Contact

    /// Her phone and e-mail, as she typed them. Numbers stay left to right inside a right-to-left language.
    @ViewBuilder
    private var contact: some View {
        let lines = [client.phoneE164, client.email].compactMap { $0 }.map(BidiIsolate.wrapLeftToRight)
        if !lines.isEmpty {
            Text(spoken: lines.joined(separator: " · "), locale: locale)
                .font(Typography.meta)
                .foregroundStyle(HeroPalette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("clientProfile.contact")
        }
    }

    /// A chip that leads somewhere is a button the size of a finger; the others are labels.
    @ViewBuilder
    private func chipView(_ chip: ClientProfileChip) -> some View {
        switch chip {
        case .noShows:
            NavigationLink(value: AgendaRoute.noShowHistory(clientID: client.id)) { tappable(chip) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("clientProfile.chip.noShows")
        case .onlineBookingStopped, .archived:
            Button(action: onEdit) { tappable(chip) }
                .buttonStyle(.plain)
                .accessibilityHint(Text("clientProfile.chip.editHint"))
                .accessibilityIdentifier("clientProfile.chip.\(chip == .archived ? "archived" : "bookingStopped")")
        case .tag, .cancelsOften:
            HeroChip(chip: chip, showsChevron: false)
        }
    }

    private func tappable(_ chip: ClientProfileChip) -> some View {
        HeroChip(chip: chip, showsChevron: true)
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
    }

    /// Message, call and edit, small and side by side: the record's main action is the next step below.
    private var actions: some View {
        HStack(spacing: Spacing.md) {
            if canMessage {
                heroAction(icon: .chat, title: "clientProfile.message", identifier: "clientProfile.messageButton",
                           action: onMessage)
            }
            if canCall {
                heroAction(icon: .phone, title: "clientProfile.call", identifier: "clientProfile.callButton",
                           action: onCall)
            }
            heroAction(icon: .pencil, title: "clientProfile.edit", identifier: "clientProfile.editAction",
                       action: onEdit)
            Spacer(minLength: 0)
        }
    }

    private func heroAction(
        icon: Icon, title: LocalizedStringKey, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: Spacing.xs) {
                Image(icon: icon)
                    .iconFont(17, weight: .medium)
                    .foregroundStyle(HeroPalette.ink)
                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                    .background(HeroPalette.raised, in: Circle())
                    .accessibilityHidden(true)
                Text(title)
                    .font(Typography.footnote)
                    .foregroundStyle(HeroPalette.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(minWidth: 64, minHeight: Spacing.touchTarget)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
}

private struct HeroChip: View {
    let chip: ClientProfileChip
    let showsChevron: Bool
    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: Spacing.xs + Spacing.xxs) {
            if case .tag = chip {
                Circle().fill(Palette.rose).frame(width: 6, height: 6).accessibilityHidden(true)
            }
            text
                .font(Typography.caption)
                .foregroundStyle(HeroPalette.ink)
            if showsChevron {
                Image(icon: .forward)
                    .iconFont(10, weight: .semibold)
                    .foregroundStyle(HeroPalette.ink)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Spacing.row)
        .frame(minHeight: 28)
        .background(HeroPalette.raised, in: Capsule())
        .accessibilityElement(children: .combine)
    }

    private var text: Text {
        switch chip {
        case .tag(let name):
            Text(verbatim: name)
        case .cancelsOften:
            Text("clientProfile.chip.cancelsOften")
        case .noShows(let count):
            Text(LocalizedStringResource("clientProfile.chip.noShows", defaultValue: "\(count) no-shows")
                .localized(in: locale))
        case .onlineBookingStopped:
            Text("clientProfile.chip.bookingStopped")
        case .archived:
            Text("clientProfile.chip.archived")
        }
    }
}
