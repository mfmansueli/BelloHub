//
//  PlanLayout.swift
//  BelloHub
//

import CoreGraphics

/// Plan fits on one page at the default text size (owner, 2026-11-29): between the navigation bar and the tab bar of
/// an iPhone 17, and in the paywall sheet. A small iPhone (375 x 667, the SE) has about 550 pt there, so below
/// `compactHeight` the screen tightens: the hero drops its "Bello Hub Pro" line and takes a smaller inset, and the
/// sections sit closer. Larger text sizes simply scroll. Pure, so the rule is tested without a device.
enum PlanLayout {
    /// The visible height under which the screen is compact: an iPhone 17 shows about 680 pt between its bars, an SE
    /// about 550 pt, the SE's paywall sheet about 590 pt.
    static let compactHeight: CGFloat = 620

    /// Whether a page `visibleHeight` tall (between the bars) is compact; 0 means not measured yet.
    static func isCompact(visibleHeight: CGFloat) -> Bool {
        visibleHeight > 0 && visibleHeight < compactHeight
    }

    /// The space between the screen's sections.
    static func sectionSpacing(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.row : Spacing.md
    }

    /// The space between the lines of what is included.
    static func featureSpacing(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.xs : Spacing.sm
    }

    /// The hero's inset.
    static func heroPadding(isCompact: Bool) -> CGFloat {
        isCompact ? Spacing.md : Spacing.lg
    }
}
