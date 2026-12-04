//
//  RecordSectionsPin.swift
//  BelloHub
//

import CoreGraphics

/// When the record's four tabs stay in the thin bar (D161, canvas ficha-2026-12: the bar is her name, Register and the
/// tabs). The tabs in the page pin once their top reaches the bottom of the navigation bar, and come back into the
/// page at the same line, so the copy in the bar takes their place with no jump either way.
///
/// The line is the bar's bottom without the pinned copy: the copy adds its own height to the page's top inset, and
/// measuring against that inset would unpin the tabs the moment they pinned.
enum RecordSectionsPin {
    /// `sectionsTop`: the top of the tabs in the page, in the scroll view's space; `barBottom`: the page's top inset
    /// while nothing is pinned.
    static func isPinned(sectionsTop: CGFloat, barBottom: CGFloat) -> Bool {
        sectionsTop.isFinite && sectionsTop < barBottom
    }

    /// The bar's bottom to keep: the top inset is read only while nothing is pinned, since a pinned copy adds to it.
    static func barBottom(topInset: CGFloat, current: CGFloat, isPinned: Bool) -> CGFloat {
        isPinned ? current : topInset
    }
}
