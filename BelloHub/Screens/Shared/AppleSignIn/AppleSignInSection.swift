//
//  AppleSignInSection.swift
//  BelloHub
//

import AuthenticationServices
import SwiftUI

/// The app's Sign in with Apple capsule (`AppleSignInButton`) plus the honest message under it when sign-in failed;
/// while the sign-in works, `AppleSignInProgress` in its place.
struct AppleSignInSection: View {
    let viewModel: AppleSignInViewModel
    let identifier: String

    var body: some View {
        VStack(spacing: Spacing.sm) {
            button
            if let error = viewModel.error {
                Text(message(for: error))
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("\(identifier).error")
            }
        }
    }

    /// While the sign-in works (Apple answered, the server has not yet) the spinner takes the capsule's place.
    @ViewBuilder
    private var button: some View {
        if viewModel.isWorking {
            AppleSignInProgress(identifier: "\(identifier).progress")
        } else {
            AppleSignInButton(identifier: identifier, onRequest: viewModel.prepare, onCompletion: viewModel.complete)
                #if DEBUG
                .modifier(UITestAppleOverlay(identifier: identifier, action: viewModel.signInWithDevStub))
                #endif
        }
    }

    private func message(for error: AuthError) -> LocalizedStringKey {
        switch error {
        case .network: "onb.signIn.error.network"
        case .unavailable: "onb.signIn.error.unavailable"
        case .tooManyAttempts: "onb.signIn.error.tooMany"
        default: "onb.apple.error.failed"
        }
    }
}
