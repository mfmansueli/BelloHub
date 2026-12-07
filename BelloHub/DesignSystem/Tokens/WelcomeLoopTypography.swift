//
//  WelcomeLoopTypography.swift
//  BelloHub
//

import SwiftUI

/// The type of the welcome loop's stage: a picture of the app and of the client's page, drawn at a fixed size and
/// scaled with the stage, like the post she publishes (`PostTypography`). It never follows Dynamic Type or Bold Text:
/// the stage is decorative and hidden from VoiceOver (its summary, the caption and the headline carry the words), and
/// its rows must stay where the pieces that fly between them land. Sizes are the canvas's, already scaled by the
/// caller.
enum WelcomeLoopTypography {
    /// DM Sans.
    static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(FontRegistry.sansFamily, fixedSize: size).weight(weight)
    }

    /// Fraunces, for the agenda's day, the client's name and the page's question.
    static func serif(_ size: CGFloat) -> Font {
        .custom(FontRegistry.serifFamily, fixedSize: size).weight(.medium)
    }
}
