//
//  WelcomeLoopCaptionRow.swift
//  BelloHub
//

import SwiftUI

/// The caption and the pause button, between the stage and the Bello Hub mark. For VoiceOver the captions are one
/// element that says the whole loop in a sentence (they change too fast to be read one by one), then the button.
struct WelcomeLoopCaptionRow: View {
    let viewModel: WelcomeLoopViewModel
    let mode: WelcomeLoopMode

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            WelcomeLoopCaption(viewModel: viewModel, mode: mode)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("onb.welcome.loop.summary"))
                .accessibilityIdentifier("welcome.loop")
            WelcomeLoopPauseButton(isPlaying: viewModel.isPlaying) { viewModel.togglePause() }
        }
    }
}
