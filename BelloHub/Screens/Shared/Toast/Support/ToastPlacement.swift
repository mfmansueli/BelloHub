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

    /// The gap between the pill and a floating dock under it.
    static let dockGap: CGFloat = Spacing.sm

    /// The space under the pill, inside a safe area that ends `safeArea` above the bottom of the screen. With a
    /// floating dock `dock` tall at the bottom of that safe area (`FloatingDockHeight`), the pill floats above it, so
    /// it never covers the dock's button or its line ("6 chosen").
    static func padding(safeArea: CGFloat, inPresentation: Bool, dock: CGFloat = 0) -> CGFloat {
        max(
            (inPresentation ? presentationClearance : clearance) - safeArea,
            dock > 0 ? dock + dockGap : 0,
            Spacing.md
        )
    }
}
