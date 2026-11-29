//
//  PlanLayout.swift
//  BelloHub
//

import CoreGraphics

/// Plan fits on one page at the default text size (owner, 2026-11-29): between the navigation bar and the tab bar of
/// an iPhone 17 (about 675 pt), and in the paywall sheet (about 708 pt, with a headline and a notice in place of the
/// hero). Where the page is shorter than its mode's `compactHeight` the screen tightens: the hero drops its
/// "Bello Hub Pro" line and takes a smaller inset and title, the paywall headline and its notice get smaller, the
/// included lines a size smaller, and the sections sit closer. That covers the paywall on an iPhone 17 and both modes
/// on a small iPhone (375 x 667, the SE: about 510 pt for Plan and 577 pt for the sheet). Larger text sizes simply
/// scroll. Pure, so the rule is tested without a device.
enum PlanLayout {
    /// The visible height (between the bars, measured on the scroll view) under which a mode is compact.
    static func compactHeight(for mode: PlanViewModel.Mode) -> CGFloat {
        switch mode {
        case .plan: 620
        case .paywall: 760
        }
    }

    /// Whether a page `visibleHeight` tall is compact; 0 means not measured yet.
    static func isCompact(visibleHeight: CGFloat, mode: PlanViewModel.Mode) -> Bool {
        visibleHeight > 0 && visibleHeight < compactHeight(for: mode)
    }

    /// The space between the screen's sections.
    static func sectionSpacing(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.sm : Spacing.md
    }

    /// The space between the lines of what is included.
    static func featureSpacing(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.xxs : Spacing.xs
    }

    /// The included lines' size.
    static func featureFont(isCompact: Bool) -> TypographyToken {
        isCompact ? Typography.meta : Typography.callout
    }

    /// The hero's inset.
    static func heroPadding(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.md : Spacing.lg
    }

    /// Above the first section, and between the purchase button and the small print.
    static func topPadding(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.xs : Spacing.sm
    }

    static func actionSpacing(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.sm : Spacing.row
    }

    /// Above and below the words of a period tile.
    static func tileVerticalPadding(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.sm : Spacing.row
    }

    /// The hero's status and the paywall's headline.
    static func titleFont(isCompact: Bool) -> TypographyToken {
        isCompact ? Typography.subtitle : Typography.title
    }
}
