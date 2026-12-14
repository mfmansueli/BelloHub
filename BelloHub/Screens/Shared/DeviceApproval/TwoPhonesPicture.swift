//
//  TwoPhonesPicture.swift
//  BelloHub
//

import SwiftUI

/// Her other iPhone, an arrow and this one (K4, K20, FD-41): the key goes from the device she already uses to the new
/// one. A picture only, so VoiceOver skips it; the title says the same in words. The arrow is the accent while she
/// waits for the approval and quiet once the number expired.
struct TwoPhonesPicture: View {
    var isWaiting = true

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(icon: .iPhone).font(Typography.title).foregroundStyle(Palette.ink2)
            Image(icon: .arrowForward).font(Typography.bodyStrong)
                .foregroundStyle(isWaiting ? Palette.roseText : Palette.ink3)
            Image(icon: .iPhone).font(Typography.moment).foregroundStyle(Palette.ink)
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}
