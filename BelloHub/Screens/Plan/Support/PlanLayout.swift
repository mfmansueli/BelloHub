//
//  PlanLayout.swift
//  BelloHub
//

import CoreGraphics

/// Plan fits on one page at the default text size (owner, 2026-11-29; canvas v4, D178): between the navigation bar
/// and the tab bar (about 675 pt on an iPhone 17, 510 pt on a 375 x 667 SE), and in the paywall sheet (about 708 pt
/// and 577 pt). The page's measured height sets its `Density`; each step makes the hero and the gaps smaller without
/// dropping a benefit, a price, the purchase button or the links App Review 3.1.2 asks for (Restore, Terms, Privacy).
/// The small billing paragraph sits last and may need a scroll. Larger text sizes simply scroll. Pure, so the rule is
/// tested without a device.
enum PlanLayout {
    enum Density: Equatable {
        /// The page as designed.
        case regular
        /// A shorter page (the paywall sheet on an iPhone 17): a smaller hero and closer sections.
        case compact
        /// A small iPhone (the SE): the smallest hero and the closest sections.
        case tight
    }

    /// The visible height (between the bars, measured on the scroll view) under which a page is compact.
    static func compactHeight(for mode: PlanViewModel.Mode) -> CGFloat {
        switch mode {
        case .plan: 700
        case .paywall: 760
        }
    }

    /// The visible height under which a page is tight.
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

    // MARK: - Fitting words

    /// How far a row's price may shrink to stay on one line: a price split inside the number reads as two numbers
    /// ("₺3.499,|99" on an SE at the default size, "Rp169.|000" at xxxLarge; SNAP-1).
    static let priceMinimumScale: CGFloat = 0.7

    /// How far the saving's pill may shrink before it would be cut.
    static let badgeMinimumScale: CGFloat = 0.75

    // MARK: - Sizes

    /// The hero's height: the aurora, the icon, the wordmark and the door's line.
    static func heroHeight(_ density: Density) -> CGFloat {
        switch density {
        case .regular: 186
        case .compact: 160
        case .tight: 132
        }
    }

    /// The brand icon in the hero.
    static func iconSize(_ density: Density) -> CGFloat {
        switch density {
        case .regular: 88
        case .compact: 72
        case .tight: 56
        }
    }

    /// The space between the screen's sections.
    static func sectionSpacing(_ density: Density) -> CGFloat {
        switch density {
        case .regular: Spacing.md
        case .compact: Spacing.row
        case .tight: Spacing.sm
        }
    }

    /// The space between the benefit lines.
    static func benefitSpacing(_ density: Density) -> CGFloat {
        density == .regular ? Spacing.row : Spacing.sm
    }

    /// Above the first section.
    static func topPadding(_ density: Density) -> CGFloat {
        density == .regular ? Spacing.sm : 0
    }

    /// Between the purchase button and the small print.
    static func actionSpacing(_ density: Density) -> CGFloat {
        density == .regular ? Spacing.sm : Spacing.xs
    }

    /// Above and below the words of a plan row.
    static func rowVerticalPadding(_ density: Density) -> CGFloat {
        density == .tight ? Spacing.sm : Spacing.row
    }

    /// The headline, the same for every door. At the accessibility text sizes always the smaller serif, so a long
    /// word keeps the width (SNAP-1).
    static func headlineFont(_ density: Density, accessibilitySize: Bool = false) -> TypographyToken {
        density == .regular && !accessibilitySize ? Typography.subtitle : Typography.barName
    }
}
