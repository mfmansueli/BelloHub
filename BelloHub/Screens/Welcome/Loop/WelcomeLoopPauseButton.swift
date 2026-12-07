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

    private static let pause = LocalizedStringResource("onb.welcome.loop.pause")
    private static let play = LocalizedStringResource("onb.welcome.loop.play")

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
        .accessibilityLabel(Text(isPlaying ? Self.pause : Self.play))
        .accessibilityIdentifier("welcome.loop.pause")
    }
}
