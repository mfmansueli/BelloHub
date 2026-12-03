//
//  UITestAppleOverlay.swift
//  BelloHub
//

#if DEBUG
import AuthenticationServices
import SwiftUI

/// In a UI-test launch the system Apple sheet cannot be driven, so a transparent button over the real native button
/// runs `action` instead (sign the dev Apple user in, or re-authorize before deleting the account). The real button
/// stays drawn underneath, so the audits still measure its layout, and the stand-in says what Apple's button says in
/// her language (EN-21 read "Continue with Apple" in a Portuguese capture: the stand-in's own English). DEBUG only.
struct UITestAppleOverlay: ViewModifier {
    let identifier: String
    let action: () -> Void

    /// What VoiceOver reads on Apple's own button, in the language the app runs in; the brand alone when the system
    /// gives no label.
    static var appleLabel: String {
        let button = ASAuthorizationAppleIDButton(authorizationButtonType: .continue, authorizationButtonStyle: .black)
        return button.accessibilityLabel ?? "Apple"
    }

    func body(content: Content) -> some View {
        if LaunchOptions.current.isUITesting {
            content
                .accessibilityHidden(true)
                .overlay {
                    Button(action: action) { Color.clear }
                        .accessibilityLabel(Text(verbatim: Self.appleLabel))
                        .accessibilityIdentifier(identifier)
                }
        } else {
            content
        }
    }
}
#endif
