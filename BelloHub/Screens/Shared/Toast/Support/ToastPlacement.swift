//
//  ToastPlacement.swift
//  BelloHub
//

import CoreGraphics

/// Where the toast sits (the approved prototype): centered near the bottom, above the tab bar or a screen's one bottom
/// button, and right above the keyboard while it is up.
enum ToastPlacement {
    /// From the bottom of the screen to the pill.
    static let clearance: CGFloat = 96

    /// The space under the pill, inside a safe area that ends `safeArea` above the bottom of the screen.
    static func padding(safeArea: CGFloat) -> CGFloat {
        max(clearance - safeArea, Spacing.md)
    }
}
