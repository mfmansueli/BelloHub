//
//  ToastPlacement.swift
//  BelloHub
//

import CoreGraphics

/// Where the toast sits (the approved prototype): centered near the bottom, above the tab bar, or above the one button
/// of a sheet, and right above the keyboard while it is up.
enum ToastPlacement {
    /// From the bottom of the screen to the pill (14M).
    static let clearance: CGFloat = 96
    /// The same in a sheet or a cover, whose button is taller than the tab bar (12E).
    static let presentationClearance: CGFloat = 118

    /// The space under the pill, inside a safe area that ends `safeArea` above the bottom of the screen.
    static func padding(safeArea: CGFloat, inPresentation: Bool) -> CGFloat {
        max((inPresentation ? presentationClearance : clearance) - safeArea, Spacing.md)
    }
}
