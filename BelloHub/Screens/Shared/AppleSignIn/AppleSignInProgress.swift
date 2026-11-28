//
//  AppleSignInProgress.swift
//  BelloHub
//

import SwiftUI

/// What stands in place of the Sign in with Apple capsule while the step it started is still working (Apple answered;
/// the sign-in, or the deletion it confirms, has not finished): a spinner at the capsule's height, so nothing moves and
/// there is nothing to tap twice. Apple's own button cannot show a spinner in its label, and dimming it alone said
/// nothing (the owner waited on Welcome with no sign that anything was happening). Welcome, Sign in, Session expired
/// and Delete account show it.
struct AppleSignInProgress: View {
    /// Its words for VoiceOver; without them the system says the spinner is in progress.
    var label: Text?
    let identifier: String
    var tint = Palette.ink

    var body: some View {
        if let label {
            spinner.accessibilityLabel(label)
        } else {
            spinner
        }
    }

    private var spinner: some View {
        ProgressView()
            .tint(tint)
            .frame(maxWidth: .infinity, minHeight: BelloButtonStyle.standardHeight)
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
