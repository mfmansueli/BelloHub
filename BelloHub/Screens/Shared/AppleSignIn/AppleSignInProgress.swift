//
//  AppleSignInProgress.swift
//  BelloHub
//

import SwiftUI

/// What stands in for the Sign in with Apple capsule while the step it started is still working (Apple answered; the
/// sign-in, or the deletion it confirms, has not finished): the same capsule, size and appearance-based color
/// (`AppleButtonPalette`), with a spinner in the button's ink at its center, so nothing moves and there is nothing to
/// tap twice. Apple's own button cannot show a spinner in its label, and dimming it alone said nothing (the owner waited
/// on Welcome with no sign that anything was happening); a lone spinner in the capsule's gap looked like a hole.
/// Welcome, Sign in, Session expired and Delete account show it.
struct AppleSignInProgress: View {
    /// Its words for VoiceOver; without them the system says the spinner is in progress.
    var label: Text?
    let identifier: String

    var body: some View {
        if let label {
            capsule.accessibilityLabel(label)
        } else {
            capsule
        }
    }

    private var capsule: some View {
        Capsule()
            .fill(AppleButtonPalette.fill)
            .frame(maxWidth: .infinity)
            // The height `AppleSignInButton` has, so the swap moves nothing.
            .frame(height: BelloButtonStyle.standardHeight)
            .overlay { ProgressView().tint(AppleButtonPalette.ink) }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(identifier)
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        AppleSignInProgress(identifier: "preview.apple.progress")
        AppleSignInButton(identifier: "preview.apple", onRequest: { _ in }, onCompletion: { _ in })
    }
    .padding()
    .background(Palette.bg)
}
