//
//  AppleSignInButton.swift
//  BelloHub
//

import AuthenticationServices
import SwiftUI

/// The one Sign in with Apple button of the app (D114): Apple's own button, so the label, the logo, the localization
/// and right to left stay the system's, in a capsule at the height of the primary button
/// (`BelloButtonStyle.standardHeight`), so it sits in the app's button hierarchy instead of beside it. The HIG lets
/// the corner radius change and keeps the label and the styles: black on light and white on dark, both above 4.5:1.
/// Welcome, Sign in, Session expired and the re-authorization before deleting the account use it; none draws its own.
/// Callers add the DEBUG UI-test overlay (`UITestAppleOverlay`), which needs an action of their own.
struct AppleSignInButton: View {
    let identifier: String
    let onRequest: (ASAuthorizationAppleIDRequest) -> Void
    let onCompletion: (Result<ASAuthorization, any Error>) -> Void

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        SignInWithAppleButton(.continue, onRequest: onRequest, onCompletion: onCompletion)
            .signInWithAppleButtonStyle(Self.isWhite(in: colorScheme) ? .white : .black)
            .frame(height: BelloButtonStyle.standardHeight)
            .clipShape(Capsule())
            // Apple's button keeps the style it was created with: when the appearance arrives after the first frame
            // (a dark iPhone, `-uiDark`, a switch while the screen is open) it stayed black on the near-black page.
            // A new identity per appearance rebuilds it in the right style.
            .id(colorScheme)
            .accessibilityIdentifier(identifier)
    }

    /// Apple's rule: the white button on a dark page, the black one on a light page, so its edge always stands out
    /// (`AppleSignInButtonTests` measures each against `Palette.bg`).
    static func isWhite(in colorScheme: ColorScheme) -> Bool {
        colorScheme == .dark
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        AppleSignInButton(identifier: "preview.apple", onRequest: { _ in }, onCompletion: { _ in })
        Button {} label: { Text(verbatim: "Primary") }
            .buttonStyle(.belloPrimary)
    }
    .padding()
    .background(Palette.bg)
}
