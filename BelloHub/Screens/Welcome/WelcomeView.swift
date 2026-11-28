//
//  WelcomeView.swift
//  BelloHub
//

import SwiftUI

/// 1.1 Onb-1-Welcome (layout B, D114): a sample client record, the headline "Your calendar, with each client's record",
/// four rows on what the app does, and Sign in with Apple pinned under them (D44), with the phone number where the
/// build can send a code. At the default text size it all fits on one plane on every supported iPhone, in every
/// localization (`WelcomeFitTests`); where the sample record would push the rows off the screen (an iPhone SE) it
/// steps aside, never the rows. At the larger text sizes the screen scrolls instead of cutting anything.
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
            // The first form that fits the visible height wins: with the sample record, then without it in a scroll
            // view that only scrolls when the text is too tall for the screen (the accessibility sizes).
            ViewThatFits(in: .vertical) {
                content(showsCard: true, minHeight: proxy.size.height)
                ScrollView {
                    content(showsCard: false, minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .background(Palette.bg)
        .safeAreaInset(edge: .bottom) {
            WelcomeActions(appleSignIn: appleSignIn, offersPhone: offersPhone, onUsePhone: onUsePhone)
        }
    }

    private func content(showsCard: Bool, minHeight: CGFloat) -> some View {
        WelcomeContent(showsCard: showsCard).frame(minHeight: minHeight, alignment: .top)
    }
}

#if DEBUG
#Preview {
    WelcomeView(
        session: SessionService(provider: LocalDevAuthProvider(defaults: .standard)), onSignedIn: {}, onUsePhone: {}
    )
}
#endif
