//
//  WelcomeLoopPalette.swift
//  BelloHub
//

import SwiftUI

/// The colors only the welcome loop's stage uses (D194): the client's phone, the WhatsApp wall, her finger's touch, the
/// sheen that crosses the complete record, and the illustrated cheek. The app's own pieces in it (cards, rows, chips,
/// the camera's controls) keep their `Palette`, `IconTile.Area` and `CameraPalette` tokens, so the stage looks like
/// the app in light, dark and Increase Contrast. The skin is an illustration of skin, the same in light and dark.
enum WelcomeLoopPalette {
    /// The client's phone around its screen.
    static let phoneBody = Color(light: 0x141414, dark: 0x3A3A3A)
    /// The shadow under the client's phone.
    static let phoneShadow = Color(uiColor: UIColor { traits in
        UIColor(white: 0, alpha: traits.userInterfaceStyle == .dark ? 0.6 : 0.22)
    })
    /// The shadow under the card of the agenda and the record.
    static let cardShadow = Color(uiColor: UIColor { traits in
        UIColor(white: 0, alpha: traits.userInterfaceStyle == .dark ? 0.6 : 0.16)
    })
    /// The phone's island.
    static let island = Color(hex: 0x000000)
    /// WhatsApp's wall behind the bubbles.
    static let chatWall = Color(light: 0xECE8E1, dark: 0x111817)
    /// Her finger: a soft disc with a light ring.
    static let touch = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(white: 1, alpha: 0.26) : UIColor(red: 20 / 255, green: 20 / 255, blue: 20 / 255, alpha: 0.22)
    })
    static let touchRing = Color(uiColor: UIColor { traits in
        UIColor(white: 1, alpha: traits.userInterfaceStyle == .dark ? 0.9 : 0.95)
    })
    /// The light that crosses the complete record once.
    static let sheen = Color(uiColor: UIColor { traits in
        UIColor(white: 1, alpha: traits.userInterfaceStyle == .dark ? 0.10 : 0.6)
    })
    /// The before and after's divider and its knob, white over the picture, with the knob's arrows.
    static let divider = Color(hex: 0xFFFFFF)
    static let dividerInk = Color(hex: 0x141414)
    /// The shade under "Illustration" on the picture: white on it reads 4.5:1 over the lightest skin
    /// (`WelcomeLoopContrastTests`).
    static let tagShade = Color(uiColor: UIColor(white: 0, alpha: 0.55))
    /// The camera's thirds lines.
    static let cameraGuide = Color(uiColor: UIColor(white: 1, alpha: 0.35))
    /// The camera's line "Lined up with the before photo" and its bars.
    static let cameraLine = Color(uiColor: UIColor(white: 0, alpha: 0.62))
    static let cameraBar = Color(uiColor: UIColor(white: 0, alpha: 0.72))
    static let cameraBottom = Color(uiColor: UIColor(white: 0, alpha: 0.78))
    static let cameraButton = Color(hex: 0x2A2A2A)
    static let cameraPill = Color(hex: 0x1E1E1E)
    static let cameraPillEdge = Color(hex: 0x3A3A3A)
    static let flash = Color(hex: 0xFFFFFF)

    // MARK: - The illustrated cheek

    /// The skin, light at the top left to deeper at the bottom right.
    static let skin = [Color(hex: 0xECC6A8), Color(hex: 0xE0AE8E), Color(hex: 0xD39E7E)]
    /// The shade toward the jaw and the fold by the nose.
    static let skinShade = Color(hex: 0xA9735A)
    static let skinFold = Color(hex: 0xA56E50)
    /// The light on the cheekbone.
    static let skinGlow = Color(hex: 0xFFF4EA)
    /// Pores, freckles and sun spots: browns, never red.
    static let pore = Color(hex: 0x9A6A4E)
    static let freckle = Color(hex: 0xA86C48)
    static let sunSpot = Color(hex: 0xA8704E)
    /// The even tone "after".
    static let evenTone = Color(hex: 0xF4D3BC)
    /// The lightest point of the skin, where the words on the picture are measured.
    static let lightestSkin = Color(hex: 0xF6EEE8)
}
