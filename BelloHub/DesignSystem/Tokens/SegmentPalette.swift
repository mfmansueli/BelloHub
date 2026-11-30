//
//  SegmentPalette.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The colors of the system segmented control, which `SegmentGrid` draws when a word would not fit the system
/// segments, so both forms of a section switcher look the same (D139c, owner IMG_7888 native vs IMG_7890 fallback: the
/// fallback's brown fill and white ring read as another control). Measured on iOS 26's `UISegmentedControl` on the
/// app's background (`NativeSegmentProbeTests`, the owner's IMG_7888): the track is the system's tertiary fill
/// (#262628 on the dark background) and the thumb a plain gray (#636366 dark, white with a soft shadow light); the
/// words stay `Palette.ink` in both cells, as the system's do.
enum SegmentPalette {
    /// The capsule track behind the segments.
    static let track = Color(uiColor: .tertiarySystemFill)
    /// The chosen segment's capsule.
    static let thumb = Color(light: 0xFFFFFF, dark: 0x636366)
    /// The thumb's soft shadow in light mode, which is what lifts the white thumb off the light track.
    static let thumbShadow = Color(light: 0x000000, dark: 0x000000).opacity(0.12)
}
