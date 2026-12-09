//
//  ClientModeLockedView.swift
//  BelloHub
//

import SwiftUI

/// Locked for idleness (F9h): two minutes without a touch and client mode covers itself, keeping what was done.
/// "Continue with Face ID" is hers (her face or passcode); "Start over" clears it for the client, showing nothing.
struct ClientModeLockedView: View {
    let viewModel: ClientModeViewModel

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Spacer(minLength: Spacing.section)
            Image(icon: .lock)
                .iconFont(40, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
            Text("clientMode.locked")
                .font(Typography.title)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("clientMode.locked.title")
            Text("clientMode.locked.message")
                .font(Typography.body)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            if viewModel.ownerCheckFailed {
                StatusLine(text: Text("clientMode.handBack.failed"), icon: .lock, tone: .attention)
            }
            Spacer(minLength: Spacing.section)
            VStack(spacing: Spacing.sm) {
                Button { Task { await viewModel.continueAfterLock() } } label: {
                    Label { Text("clientMode.locked.continue") } icon: { Image(icon: .faceID) }
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("clientMode.locked.continue")
                Button(action: viewModel.startOver) {
                    Text("clientMode.locked.startOver").frame(maxWidth: .infinity)
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("clientMode.locked.startOver")
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.bg.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityIdentifier("clientMode.locked")
    }
}
