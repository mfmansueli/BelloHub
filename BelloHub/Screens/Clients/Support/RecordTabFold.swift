//
//  RecordTabFold.swift
//  BelloHub
//

import CoreGraphics

/// Where the record's tab picker rests, and how tall a tab is (D175, canvas ficha-abas-2026-12). A tap on any tab folds
/// the top away and parks the picker under the bar, in the same place for every tab. The scroll view can park it there
/// only when there is a whole page below it, so every tab is at least as tall as the page under the picker. A short tab
/// leaves empty space at the bottom. Before, History had no such height and the others a guessed one, so the scroll
/// view stopped short at a different place for each tab and the picker jumped. Pure.
enum RecordTabFold {
    /// The page the scroll view shows between the navigation bar and the tab bar. The scroll view reaches under both
    /// bars, so its full height less the bars' insets is the page; that is also how the scroll view decides how far it
    /// can go. (Its container size is the page already: taking the insets off it again left every tab 199 pt short on
    /// an iPhone 17, and a short tab stopped the scroll before the tabs reached the bar.)
    static func visibleHeight(scrollHeight: CGFloat, topInset: CGFloat, bottomInset: CGFloat) -> CGFloat {
        max(0, scrollHeight - topInset - bottomInset)
    }

    /// The least height of a tab's content: the page under the parked picker. That is the page less the gap left
    /// above the picker, the picker itself, the space between it and the tab, and the padding that ends the page.
    /// With it, the gap, the picker, the space, the tab and the padding fill exactly one page.
    static func tabMinHeight(
        visibleHeight: CGFloat, gapAbove: CGFloat, pickerHeight: CGFloat, spacing: CGFloat, bottomPadding: CGFloat
    ) -> CGFloat {
        max(0, visibleHeight - gapAbove - pickerHeight - spacing - bottomPadding)
    }
}
