//
//  EmptyState.swift
//  BelloHub
//

import SwiftUI

/// Two or three overlapping shapes in the brand illustration fills and one symbol, a title, one line saying what to do
/// next, and the actions. Every list and every screen that loads data defines this state.
///
/// The state owns its buttons (`EmptyStateAction`): primary first, then secondary, each at the full content width with
/// 12 pt between them, and the tertiary text actions under them, so no host stacks its own buttons beside a state and
/// every empty state in the app lines up the same way. An optional footnote (an address she can copy) closes the block.
/// When the state is the whole screen, the host puts it in `CenteredScreen` (`.centeredOnScreen()`).
struct EmptyState: View {
    /// What sits above the title.
    enum Artwork {
        /// The brand's composed shapes: an empty list, a missing record, an error.
        case brand
        /// One neutral tile, for news that is neither good nor bad (the Calendar's day off, D118).
        case neutral
    }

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
            case .brand: illustration
            case .neutral:
                IconTile(icon: icon, isChosen: false, side: min(tileSide, Self.maxTileSide)).accessibilityHidden(true)
            }
            VStack(spacing: Spacing.md) {
                title
                    .font(Typography.section)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                message
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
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
            VStack(spacing: Spacing.row) {
                ForEach(arranged.glass) { button($0) }
            }
            ForEach(arranged.tertiary) { button($0) }
            if let footnote {
                footnote
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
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
        case .secondary: .belloSecondary
        case .tertiary: .belloTertiary
        }
    }

    // MARK: - Illustration

    private var illustration: some View {
        ZStack {
            Circle().fill(Palette.roseFill).frame(width: 84, height: 84).directionalOffset(x: -18, y: 6)
            Circle().fill(Palette.sageFill).frame(width: 64, height: 64).directionalOffset(x: 22, y: -8)
            RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                .fill(Palette.peachFill).frame(width: 56, height: 56).directionalOffset(x: 4, y: 20)
            Image(icon: icon)
                .iconFont(26, weight: .medium)
                .foregroundStyle(Palette.roseDeepText)
        }
        .frame(height: 110)
        .accessibilityHidden(true)
    }
}
