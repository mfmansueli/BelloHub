//
//  WelcomeActions.swift
//  BelloHub
//

import SwiftUI

/// Welcome's buttons, pinned under the content: Sign in with Apple, the main way in that creates or opens the
/// workspace alike (D44), and the phone number where the build can send a code (`SessionService.supportsPhoneSignIn`).
/// Its own view so `WelcomeFitTests` measures the same buttons the screen shows.
struct WelcomeActions: View {
    let appleSignIn: AppleSignInViewModel
    let offersPhone: Bool
    let onUsePhone: () -> Void

    var body: some View {
        VStack(spacing: Spacing.sm) {
            AppleSignInSection(viewModel: appleSignIn, identifier: "signIn.appleButton")
            if offersPhone {
                Button(action: onUsePhone) { Text("onb.apple.usePhone") }
                    .buttonStyle(.belloSecondary)
                    // A second way in while the Apple sign-in still works would race it.
                    .disabled(appleSignIn.isWorking)
                    .accessibilityIdentifier("welcome.phoneButton")
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .motionBar()
    }
}

#if DEBUG
#Preview {
    WelcomeActions(
        appleSignIn: AppleSignInViewModel(
            session: SessionService(provider: LocalDevAuthProvider(defaults: .standard)), onSignedIn: {}
        ),
        offersPhone: true, onUsePhone: {}
    )
}
#endif
