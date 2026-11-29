//
//  PlanLayout.swift
//  BelloHub
//

import CoreGraphics

/// Plan fits on one page at the default text size (owner, 2026-11-29): between the navigation bar and the tab bar
/// (about 675 pt on an iPhone 17, 510 pt on a 375 x 667 SE), and in the paywall sheet (about 708 pt and 577 pt, with a
/// headline and a notice in place of the hero). The page's measured height sets its `Density`; each step tightens it
/// without dropping anything App Review 3.1.2 asks for (the billing paragraph, Restore, Terms, Privacy) or the price
/// and period of each tile. Larger text sizes simply scroll. Pure, so the rule is tested without a device.
enum PlanLayout {
    enum Density: Equatable {
        /// The page as designed.
        case regular
        /// The paywall on an iPhone 17: no eyebrow, a smaller title, a compact notice, closer sections.
        case compact
        /// A small iPhone (the SE): also no "Both include everything" line, no paywall message under its headline
        /// (the headline already says it), smaller included lines and prices, and the closest sections.
        case tight
    }

    /// The visible height (between the bars, measured on the scroll view) under which a mode is compact.
    static func compactHeight(for mode: PlanViewModel.Mode) -> CGFloat {
        switch mode {
        case .plan: 620
        case .paywall: 760
        }
    }

    /// The visible height under which a mode is tight.
    static func tightHeight(for mode: PlanViewModel.Mode) -> CGFloat {
        switch mode {
        case .plan: 620
        case .paywall: 640
        }
    }

    /// The density of a page `visibleHeight` tall; 0 means not measured yet.
    static func density(visibleHeight: CGFloat, mode: PlanViewModel.Mode) -> Density {
        guard visibleHeight > 0 else { return .regular }
        if visibleHeight < tightHeight(for: mode) { return .tight }
        if visibleHeight < compactHeight(for: mode) { return .compact }
        return .regular
    }

    // MARK: - What shows

    /// "★ Bello Hub Pro" above the hero's title: only at full size, and not when the title already is the plan's name
    /// (an active plan).
    static func showsEyebrow(_ density: Density, state: SubscriptionState) -> Bool {
        if case .active = state { return false }
        return density == .regular
    }

    /// How far a tile's price may shrink to stay on one line: a price split inside the number reads as two numbers
    /// ("₺3.499,|99" on an SE at the default size, "Rp169.|000" at xxxLarge; SNAP-1).
    static let priceMinimumScale: CGFloat = 0.7

    /// How far the yearly tile's saving tab may shrink before it would be cut ("Économisez 17 %" at xxxLarge).
    static let badgeMinimumScale: CGFloat = 0.75

    /// "Both include everything" under the tiles.
    static func showsSameFeaturesLine(_ density: Density) -> Bool {
        density != .tight
    }

    /// The paywall's message under its headline, which already says what happened.
    static func showsPaywallMessage(_ density: Density) -> Bool {
        density != .tight
    }

    static func usesCompactNotice(_ density: Density) -> Bool {
        density != .regular
    }

    // MARK: - Sizes

    /// The space between the screen's sections.
    static func sectionSpacing(_ density: Density) -> CGFloat {
        switch density {
        case .regular: Spacing.md
        case .compact: Spacing.sm
        case .tight: Spacing.xs
        }
    }

    /// The space between the lines of what is included.
    static func featureSpacing(_ density: Density) -> CGFloat {
        density == .regular ? Spacing.xs : Spacing.xxs
    }

    /// The included lines' size.
    static func featureFont(_ density: Density) -> TypographyToken {
        switch density {
        case .regular: Typography.callout
        case .compact: Typography.meta
        case .tight: Typography.footnote
        }
    }

    /// The hero's inset; at the accessibility text sizes the tight one, so the title keeps the width.
    static func heroPadding(_ density: Density, accessibilitySize: Bool = false) -> CGFloat {
        if accessibilitySize { return Spacing.row }
        return switch density {
        case .regular: Spacing.lg
        case .compact: Spacing.md
        case .tight: Spacing.row
        }
    }

    /// Above the first section.
    static func topPadding(_ density: Density) -> CGFloat {
        density == .regular ? Spacing.sm : Spacing.xs
    }

    /// Between the purchase button and the small print.
    static func actionSpacing(_ density: Density) -> CGFloat {
        switch density {
        case .regular: Spacing.row
        case .compact: Spacing.sm
        case .tight: Spacing.xs
        }
    }

    /// Below the words of a period tile.
    static func tileVerticalPadding(_ density: Density) -> CGFloat {
        density == .regular ? Spacing.row : Spacing.sm
    }

    /// A period tile's price.
    static func priceFont(_ density: Density) -> TypographyToken {
        density == .tight ? Typography.bodyStrong : Typography.section
    }

    /// The hero's status and the paywall's headline. At the accessibility text sizes always the smaller serif: the
    /// larger one left French "d'abonnement" no room on an SE at accessibility3 and it broke inside the word (SNAP-1).
    static func titleFont(_ density: Density, accessibilitySize: Bool = false) -> TypographyToken {
        density == .regular && !accessibilitySize ? Typography.title : Typography.subtitle
    }
}
