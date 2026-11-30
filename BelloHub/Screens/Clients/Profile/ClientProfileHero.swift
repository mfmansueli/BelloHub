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
/// with View photo, change or remove in the circle's own menu; without one, the same tap adds one.
///
/// D128: the hero is the record's, on today's structure: the mist drifts as on Home (`HeroCard(isAnimated:)`, still
/// after a minute, with Reduce Motion or Low Power Mode); under the contact, how long she has been a client and how
/// many visits; and the latest form link's status as a chip that opens it (FORMS-B fills `link`).
struct ClientProfileHero: View {
    let client: Client
    let chips: [ClientProfileChip]
    let canCall: Bool
    let canMessage: Bool
    let onCall: () -> Void
    let onMessage: () -> Void
    let onEdit: () -> Void
    /// "Client since Mar 2025" and the visits she came to.
    var visits: Int = 0
    var formatters: Formatters?
    /// The latest form link sent to her, and where its status opens; nil hides the chip.
    var link: ClientFormLinkStatus?
    var onOpenLink: (() -> Void)?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        HeroCard(isAnimated: true) {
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
                        since
                    }
                }
                if !chips.isEmpty || link != nil {
                    FlowLayout {
                        ForEach(chips, id: \.self) { chip in chipView(chip) }
                        if let link { linkChip(link) }
                    }
                }
                actions
            }
        }
    }

    // MARK: - Photo

    /// The circle itself changes the photo (`EditablePhotoAvatar`); its initials stay at one size for the hero.
    private var avatar: some View {
        EditablePhotoAvatar(name: client.name, ownerID: client.id, size: 100, identifier: "clientProfile.photoMenu")
            .fixedAvatarText()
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

    /// "Client since Mar 2025 · Visits: 12".
    @ViewBuilder
    private var since: some View {
        if let formatters {
            let month = formatters.monthYear(client.createdAt)
            let count = visits
            let sinceText = LocalizedStringResource("clientRecord.hero.since", defaultValue: "Client since \(month)")
                .resolved(in: locale)
            let visitsText = LocalizedStringResource("clientRecord.hero.visits", defaultValue: "Visits: \(count)")
                .resolved(in: locale)
            Text(spoken: "\(sinceText) · \(visitsText)", locale: locale)
                .font(Typography.meta)
                .foregroundStyle(HeroPalette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("clientProfile.since")
        }
    }

    /// "Health form · Link shared ›": the form link's status, opened with a tap once FORMS-B is in.
    private func linkChip(_ link: ClientFormLinkStatus) -> some View {
        let state: LocalizedStringResource = link.isShared ? "clientRecord.link.shared" : "clientRecord.link.created"
        let label = "\(BidiIsolate.wrap(link.formTitle)) · \(state.resolved(in: locale))"
        return Button { onOpenLink?() } label: {
            HStack(spacing: Spacing.xs + Spacing.xxs) {
                Image(icon: .link).iconFont(11, weight: .semibold).accessibilityHidden(true)
                Text(verbatim: label).font(Typography.caption)
                if onOpenLink != nil {
                    Image(icon: .forward).iconFont(10, weight: .semibold).accessibilityHidden(true)
                }
            }
            .foregroundStyle(HeroPalette.ink)
            .padding(.horizontal, Spacing.row)
            .frame(minHeight: 28)
            .background(HeroPalette.raised, in: Capsule())
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(onOpenLink == nil)
        .accessibilityHint(Text("clientRecord.link.openHint"))
        .accessibilityIdentifier("clientProfile.chip.link")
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
