//
//  EmptyState.swift
//  BelloHub
//

import SwiftUI

/// Two or three overlapping shapes in the brand illustration fills with the screen's own symbol (D362), a serif title,
/// one line saying what to do next, and the actions. Every list and every screen that loads data defines this state.
///
/// The state owns its buttons (`EmptyStateAction`): primary first, then secondary, each at the full content width with
/// 12 pt between them, a failed page's "Try again" as a small capsule (`.retry`), and the tertiary text actions under
/// them, so no host stacks its own buttons beside a state and every empty state in the app lines up the same way.
/// Ways to start that each need a line of their own (the empty Clients list) are `.choice` actions: one card of rows
/// above the buttons, as the canvas draws them. An optional footnote (an address she can copy, what is read from the
/// contacts) closes the block.
/// When the state is the whole screen, the host puts it in `CenteredScreen` (`.centeredOnScreen()`).
struct EmptyState: View {
    /// What sits above the title.
    enum Artwork {
        /// The brand's composed shapes with the icon (`EmptyStateArt`, D362): an empty list, a missing record, an
        /// error.
        case brand
        /// One neutral tile, for news that is neither good nor bad (the Calendar's day off, D118).
        case neutral
    }

    /// The screen's own symbol: in the brand art's shapes, or alone on the neutral tile.
    let icon: Icon
    let title: Text
    let message: Text
    var artwork: Artwork
    var actions: [EmptyStateAction]
    var footnote: Text?

    @ScaledMetric(relativeTo: .title) private var tileSide: CGFloat = 64

    /// The neutral tile grows with the text up to here: at the largest sizes it reached 125 pt, bigger than the brand
    /// art and pushing the title and buttons off the screen.
    private static let maxTileSide: CGFloat = 88

    init(
        icon: Icon, title: LocalizedStringKey, message: LocalizedStringKey, artwork: Artwork = .brand,
        actions: [EmptyStateAction] = [], footnote: Text? = nil
    ) {
        self.init(
            icon: icon, title: Text(title), message: Text(message), artwork: artwork, actions: actions,
            footnote: footnote
        )
    }

    /// For a title or a message with an argument (`Text(LocalizedStringResource(...))`), which a key cannot carry.
    init(
        icon: Icon, title: Text, message: Text, artwork: Artwork = .brand, actions: [EmptyStateAction] = [],
        footnote: Text? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.artwork = artwork
        self.actions = actions
        self.footnote = footnote
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            switch artwork {
            case .brand: EmptyStateArt(icon: icon)
            case .neutral:
                IconTile(icon: icon, isChosen: false, side: min(tileSide, Self.maxTileSide)).accessibilityHidden(true)
            }
            // The serif title close over its line (MR-R9, CV-DO3, FD-53).
            VStack(spacing: Spacing.sm) {
                title
                    .font(Typography.subtitle)
                    // Past accessibility2 the serif would outgrow the sans title it replaced (about 49 pt at the
                    // largest size) and break a long word ("Buchungsanfragen") on a narrow iPhone.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                // Every line it needs: on the record's Documents a host that offered less height cut the second line
                // with "…" (FC-14).
                message
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // The words keep a wider margin than the buttons: a centered line reads better short, and the buttons
            // take the full content width the host gives the state.
            .padding(.horizontal, Spacing.lg)
            if !actions.isEmpty || footnote != nil {
                actionStack.padding(.top, Spacing.sm)
            }
        }
        .padding(.vertical, Spacing.lg)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }

    // MARK: - Actions

    private var actionStack: some View {
        let arranged = EmptyStateAction.arranged(actions)
        return VStack(spacing: 0) {
            if !arranged.choices.isEmpty {
                ListCard(dividerInset: Self.choiceDividerInset) {
                    ForEach(arranged.choices) { choice($0) }
                }
                .environment(\.isOnMist, false)
                .padding(.bottom, arranged.glass.isEmpty ? 0 : Spacing.row)
            }
            VStack(spacing: Spacing.row) {
                ForEach(arranged.glass) { button($0) }
                ForEach(arranged.retry) { retry($0) }
            }
            ForEach(arranged.tertiary) { button($0) }
            if let footnote {
                footnote
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
                    .padding(.top, Spacing.xs)
            }
        }
    }

    @ViewBuilder
    private func button(_ action: EmptyStateAction) -> some View {
        Group {
            switch action.kind {
            case .perform(let run):
                Button(action: run) { label(action) }
            case .share(let text):
                ShareLink(item: text) { label(action) }
            }
        }
        .buttonStyle(style(action.level))
        .buttonLoading(action.isLoading)
        .accessibilityIdentifier(action.identifier)
    }

    /// The capsule sized to its words while they fit on one line; a longer one (a long language at the largest sizes)
    /// takes the width and wraps, as every glass button does.
    private func retry(_ action: EmptyStateAction) -> some View {
        ViewThatFits(in: .horizontal) {
            button(action).fixedSize(horizontal: true, vertical: false)
            button(action)
        }
    }

    /// The line between choices starts under the words, past the tile, as in a settings list.
    private static let choiceDividerInset = Spacing.md + IconTile.side + Spacing.row

    @ViewBuilder
    private func choice(_ action: EmptyStateAction) -> some View {
        let row = SettingsRow(
            icon: action.icon ?? .forward, area: action.area, title: action.title, subtitle: action.subtitle,
            badge: action.badge, showsChevron: true
        )
        Group {
            switch action.kind {
            case .perform(let run): Button(action: run) { row }
            case .share(let text): ShareLink(item: text) { row }
            }
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier(action.identifier)
    }

    @ViewBuilder
    private func label(_ action: EmptyStateAction) -> some View {
        if let icon = action.icon {
            Label { action.title } icon: { Image(icon: icon) }
        } else {
            action.title
        }
    }

    private func style(_ level: EmptyStateAction.Level) -> BelloButtonStyle {
        switch level {
        case .primary: .belloPrimary
        case .secondary, .retry: .belloSecondary
        case .tertiary, .choice: .belloTertiary
        }
    }
}
