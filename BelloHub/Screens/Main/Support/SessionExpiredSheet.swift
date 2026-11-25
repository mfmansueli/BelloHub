//
//  SessionExpiredSheet.swift
//  BelloHub
//

import SwiftUI

/// 7.11 Session expired (ENTRY-ACCOUNT-10): the server refused her token, so bookings and her page stop syncing and
/// the errors said "sign in again" with nowhere to do it. The native Apple button signs her in again over the app; the
/// vault stays open and untouched. Another Apple ID signing in here meets the other-workspace screen (D-B).
struct SessionExpiredSheet: View {
    @State private var appleSignIn: AppleSignInViewModel
    private let onNotNow: () -> Void

    init(session: SessionService, onNotNow: @escaping () -> Void) {
        _appleSignIn = State(initialValue: AppleSignInViewModel(session: session, onSignedIn: {}))
        self.onNotNow = onNotNow
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("sessionExpired.title").font(Typography.title).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("sessionExpired.title")
                    Text("sessionExpired.message").font(Typography.body).foregroundStyle(Palette.ink2)
                    AppleSignInSection(viewModel: appleSignIn, identifier: "sessionExpired.appleButton")
                    Button(action: onNotNow) { Text("sessionExpired.notNow") }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("sessionExpired.notNowButton")
                }
                .padding(Spacing.gutter)
            }
            .background(Palette.bg)
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Palette.bg)
    }
}

#if DEBUG
#Preview {
    SessionExpiredSheet(session: SessionService(provider: LocalDevAuthProvider(defaults: .standard)), onNotNow: {})
}
#endif
