//
//  AppleButtonPalette.swift
//  BelloHub
//

import SwiftUI

/// Sign in with Apple's two styles, which Apple sets and the app only picks between: white on the dark page, black on
/// the light one (`AppleSignInButton.isWhite`). The stand-in capsule a working sign-in shows (`AppleSignInProgress`) is
/// drawn with them, so the button keeps its look while it works. Pure white and black, measured against each other
/// and the page in `AppleSignInButtonTests`.
enum AppleButtonPalette {
    /// The capsule: Apple's black style in light, its white style in dark.
    static let fill = Color(light: 0x000000, dark: 0xFFFFFF)
    /// What sits on the capsule (Apple's logo and words; the spinner of the stand-in).
    static let ink = Color(light: 0xFFFFFF, dark: 0x000000)
}
