//
//  CameraPalette.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// The camera's own colors (D143a): the screen is dark in both appearances, like the Camera app, so skin keeps its
/// color beside it and the controls read over any picture. Controls over the picture sit on a dark wash whose opacity
/// is chosen for the worst point, a white picture under it: words there keep 4.5:1 and icons 3:1, 7:1 and 4.5:1 with
/// Increase Contrast. Measured in `CameraPaletteContrastTests`.
enum CameraPalette {
    /// Around the picture.
    static let surround = Color(hex: 0x000000)
    /// Words, icons and the shutter's ring.
    static let label = Color(hex: 0xF5F5F4)
    /// The quiet line under the picture.
    static let note = Color(light: 0xABABA8, dark: 0xABABA8, lightIncreased: 0xD2D2CF, darkIncreased: 0xD2D2CF)
    /// Behind the controls and the labels over the picture.
    static let control = wash(red: 0x1C, green: 0x1C, blue: 0x1C, opacity: 0.74, increased: 0.92)
    /// A control that is on, and its icon.
    static let controlOn = Color(hex: 0xF5F5F4)
    static let onControlOn = Color(hex: 0x141414)
    /// The low-light notice.
    static let warning = wash(red: 0x30, green: 0x24, blue: 0x00, opacity: 0.84, increased: 0.95)
    /// The low-light notice's words, the level line when straight, the flash when on: the Camera app's yellow.
    static let yellow = Color(hex: 0xFFD60A)
    /// The dark edge of the level line, so it shows on a white picture too.
    static let lineEdge = Color(hex: 0x000000)
    /// The thin thirds lines: decorative.
    static let guide = Color(uiColor: UIColor(white: 1, alpha: 0.4))
    /// The thumbnail's edge and the shutter's ring.
    static let ring = Color(hex: 0xF5F5F4)

    private static func wash(
        red: CGFloat, green: CGFloat, blue: CGFloat, opacity: CGFloat, increased: CGFloat
    ) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(
                red: red / 255, green: green / 255, blue: blue / 255,
                alpha: traits.accessibilityContrast == .high ? increased : opacity
            )
        })
    }
}
