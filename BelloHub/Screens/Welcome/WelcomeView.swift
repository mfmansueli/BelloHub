//
//  WelcomeView.swift
//  BelloHub
//

import SwiftUI

/// 1.1 Onb-1-Welcome (layout B, D114): a sample client record, the headline "Your calendar, with each client's record",
/// four rows on what the app does, and Sign in with Apple pinned under them (D44), with the phone number where the
/// build can send a code. At the default text size it all fits on one plane on every supported iPhone, in every
/// localization (`WelcomeFitTests`); where the sample record would push the rows off the screen (an iPhone SE) it
/// steps aside, never the rows (`WelcomeFit`). At the larger text sizes the screen scrolls instead of cutting anything.
struct WelcomeView: View {
    let onUsePhone: () -> Void
    private let offersPhone: Bool

    @State private var appleSignIn: AppleSignInViewModel

    init(session: SessionService, onSignedIn: @escaping @MainActor () async -> Void, onUsePhone: @escaping () -> Void) {
        self.onUsePhone = onUsePhone
        offersPhone = session.supportsPhoneSignIn
        _appleSignIn = State(initialValue: AppleSignInViewModel(session: session, onSignedIn: onSignedIn))
    }

    var body: some View {
        GeometryReader { proxy in
            // Scrolls only when the text is too tall for the screen (the accessibility sizes).
            ScrollView {
                WelcomeContent(room: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background { MistBackdrop() }
        .safeAreaInset(edge: .bottom) {
            WelcomeActions(appleSignIn: appleSignIn, offersPhone: offersPhone, onUsePhone: onUsePhone)
        }
    }
}

#if DEBUG
#Preview {
    WelcomeView(
        session: SessionService(provider: LocalDevAuthProvider(defaults: .standard)), onSignedIn: {}, onUsePhone: {}
    )
}
#endif
