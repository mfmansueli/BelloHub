//
//  FramingPalette.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The Move and scale step (PHOTO-2) is dark in both appearances, like the system's own photo editors and camera: a
/// photo is judged against black, and the dimmed surround must look the same whatever the iPhone's setting is.
/// The scrim is the dimming outside the circle. Its opacity is chosen for the worst point, a white photo under it:
/// white text there (the title, the toolbar) keeps 4.5:1 and the circle's ring 3:1, 7:1 with Increase Contrast.
/// Measured in `FramingPaletteContrastTests`.
enum FramingPalette {
    /// Behind the photo where it does not reach.
    static let surround = Color(hex: 0x000000)
    /// What the dark bars draw their title and icons in, and the ring.
    static let label = Color(hex: 0xFFFFFF)
    /// The circle's edge, so the framed area shows even on a photo as dark as the scrim.
    static let ring = Color(hex: 0xFFFFFF)
    static let ringWidth: CGFloat = 1
    /// Over the photo outside the circle.
    static let scrim = Color(uiColor: UIColor { traits in
        UIColor(white: 0, alpha: traits.accessibilityContrast == .high ? scrimOpacityIncreased : scrimOpacity)
    })

    static let scrimOpacity: CGFloat = 0.62
    static let scrimOpacityIncreased: CGFloat = 0.8
}
