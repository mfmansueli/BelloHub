//
//  WelcomeContent.swift
//  BelloHub
//

import SwiftUI

/// Everything Welcome shows above its buttons (layout B, D114): the sample record, then the lockup, the headline and
/// the four rows (`WelcomeIntro`), in `WelcomeColumnLayout`, which fills `room` and lets the record step aside
/// where it does not fit.
struct WelcomeContent: View {
    /// The visible height between the status bar and the buttons.
    let room: CGFloat

    var body: some View {
        WelcomeColumnLayout(room: room) {
            WelcomeSampleCard().motionArrival(index: 0)
            WelcomeIntro()
        }
        .padding(.horizontal, Spacing.gutter)
    }
}

#Preview {
    WelcomeContent(room: 700).background(Palette.bg)
}
