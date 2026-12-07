//
//  WelcomeLoopPauseButton.swift
//  BelloHub
//

import SwiftUI

/// Pauses and plays the welcome loop (WCAG 2.2.2: anything that moves for more than five seconds can be paused): a
/// round 44 pt button at the end of the caption row, as the app's round buttons are drawn.
struct WelcomeLoopPauseButton: View {
    let isPlaying: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(icon: isPlaying ? .pause : .resume)
                .iconFont(15)
                .foregroundStyle(Palette.ink)
                .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                .background(Palette.roundFill, in: Circle())
                .overlay(Circle().strokeBorder(Palette.roundEdge, lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(isPlaying ? "onb.welcome.loop.pause" : "onb.welcome.loop.play"))
        .accessibilityIdentifier("welcome.loop.pause")
    }
}
