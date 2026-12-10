//
//  ClientModeDoneView.swift
//  BelloHub
//

import SwiftUI

/// The end (F9f): the client sees that it is done and hands the iPhone back. Nothing of the record shows. "Hand back"
/// asks for her Face ID or passcode; then her app comes back with "Kept in Ana's record".
struct ClientModeDoneView: View {
    let viewModel: ClientModeViewModel
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                SuccessSeal()
                    .accessibilityHidden(true)
                Text(LocalizedStringResource(
                    "clientMode.done.title", defaultValue: "All set, \(BidiIsolate.wrap(viewModel.firstName))"
                ))
                .font(Typography.title)
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("clientMode.done.title")
                Text(viewModel.request.isConsent ? "clientMode.done.signed" : "clientMode.done.answered")
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                Text(LocalizedStringResource(
                    "clientMode.done.handBack",
                    defaultValue: "Hand the iPhone back to \(BidiIsolate.wrap(professional))."
                ))
                .font(Typography.body)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.section)
        }
        .accessibilityIdentifier("clientMode.done")
        .safeAreaInset(edge: .bottom) {
            ClientModeFooter(title: "clientMode.handBack", identifier: "clientMode.done.handBack") {
                Task { await viewModel.handBack() }
            } below: {
                if viewModel.ownerCheckFailed {
                    StatusLine(text: Text("clientMode.handBack.failed"), icon: .lock, tone: .attention)
                        .accessibilityIdentifier("clientMode.handBack.failed")
                } else {
                    StatusLine(text: Text(LocalizedStringResource(
                        "clientMode.done.faceID",
                        defaultValue: "\(BidiIsolate.wrap(professional))'s Face ID opens the app again."
                    )), icon: .faceID)
                }
            }
        }
    }

    private var professional: String {
        ClientModeRules.firstName(of: profile?.profile?.displayName ?? "")
    }
}
