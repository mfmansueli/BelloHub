//
//  ClientProfileHero.swift
//  BelloHub
//

import SwiftUI

/// The one memorable card of the client record: her avatar, name, the labels the vault gives her (tags,
/// "cancels often", no-shows, "online booking stopped") and three small actions: message, call and edit. Call needs a
/// phone number; Message is always there, since its sheet can share the text another way and says so (CLI-21). The
/// chips that lead somewhere act (CLI-07): the no-shows open their history, "Online booking stopped" and "Archived"
/// open Edit, where both are switched back. The avatar is 100 pt (PHOTO-1): with a photo, a tap opens it full screen
/// with View photo, change or remove in the circle's own menu; without one, the same tap adds one.
///
/// D128: the hero is the record's, on today's structure: the mist drifts as on Home (`HeroCard(isAnimated:)`, still
/// after a minute, with Reduce Motion or Low Power Mode); under the name, how long she has been a client and how
/// many visits; and the latest form link's status as a row that opens it (FORMS-B fills `link`). D138: no written
/// phone or e-mail here, since Message and Call already reach her; the number is in Information › Contact (copyable)
/// and is the hint VoiceOver reads on Message and Call.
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
    /// The latest form link sent to her, and where its status opens; nil hides the row.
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
                        since
                    }
                }
                if !chips.isEmpty {
                    FlowLayout { ForEach(chips, id: \.self) { chip in chipView(chip) } }
                }
                if let link { linkRow(link) }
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

    /// The form link's status, opened with a tap: a row as wide as the card's content, the form over its state, so a
    /// long title wraps inside the card and the row's own edge says where it ends.
    private func linkRow(_ link: ClientFormLinkStatus) -> some View {
        let state: LocalizedStringResource = link.isShared ? "clientRecord.link.shared" : "clientRecord.link.created"
        // Over the words at the accessibility sizes, where beside the icon a long word breaks.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Spacing.row))
        return Button { onOpenLink?() } label: {
            HStack(spacing: Spacing.row) {
                layout {
                    Image(icon: .link).iconFont(15, weight: .semibold).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(verbatim: link.formTitle).font(Typography.metaStrong)
                        Text(state.localized(in: locale)).font(Typography.footnote).foregroundStyle(HeroPalette.ink2)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if onOpenLink != nil {
                    Image(icon: .forward).iconFont(13, weight: .semibold).accessibilityHidden(true)
                }
            }
            .foregroundStyle(HeroPalette.ink)
            .padding(.horizontal, Spacing.row)
            .padding(.vertical, Spacing.sm)
            .frame(minHeight: Spacing.touchTarget)
            .heroRaised(cornerRadius: Radius.tile)
            .contentShape(RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        }
        .buttonStyle(.belloRow)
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
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("clientProfile.chip.noShows")
        case .onlineBookingStopped, .archived:
            Button(action: onEdit) { tappable(chip) }
                .buttonStyle(.belloRow)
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

    /// Message, call and edit, small and side by side: the record's main action is the next step below. At the
    /// accessibility sizes one under the other, each word beside its icon, so no word breaks.
    private var actions: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.md))
        return layout {
            if canMessage {
                heroAction(icon: .chat, title: "clientProfile.message", identifier: "clientProfile.messageButton",
                           hint: phoneHint, action: onMessage)
            }
            if canCall {
                heroAction(icon: .phone, title: "clientProfile.call", identifier: "clientProfile.callButton",
                           hint: phoneHint, action: onCall)
            }
            heroAction(icon: .pencil, title: "clientProfile.edit", identifier: "clientProfile.editAction",
                       action: onEdit)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Her number as VoiceOver's hint on Message and Call (D138), left to right inside a right-to-left language.
    private var phoneHint: String? {
        client.phoneE164.map(PhoneFormatter.shown)
    }

    private func heroAction(
        icon: Icon, title: LocalizedStringKey, identifier: String, hint: String? = nil, action: @escaping () -> Void
    ) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: Spacing.row)) : AnyLayout(VStackLayout(spacing: Spacing.xs))
        return Button(action: action) {
            layout {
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
        .buttonStyle(.belloRow)
        .accessibilityHint(hint.map { Text(verbatim: $0) } ?? Text(verbatim: ""))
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
        .multilineTextAlignment(.leading)
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.xs)
        .frame(minHeight: 28)
        // A rounded rectangle, not a capsule: a long word of hers wraps onto a second line inside it.
        .heroRaised(cornerRadius: Radius.control)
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
