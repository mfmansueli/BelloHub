//
//  PlanTestResetSection.swift
//  BelloHub
//

import SwiftUI

#if DEBUG
/// Test builds only (the file is empty in Release): at the bottom of Plan, puts the free registrations back to 0 of
/// 10, so the owner can test the limit again on her own iPhone and account (2026-11-29). Reinstalling cannot do it:
/// the count lives in this iPhone's Keychain and in her vault (D59). Her clients stay. The words are not in the String
/// Catalog on purpose: only the team's test builds ever show them. UI-test launches hide it unless they pass
/// `-uiShowsTestReset`, so screenshots and audits show Plan as it ships.
struct PlanTestResetSection: View {
    @Environment(ClientRegistrationService.self) private var registration: ClientRegistrationService?
    @State private var confirms = false
    @State private var isResetting = false
    @State private var failed = false

    private var isShown: Bool {
        !LaunchOptions.current.isUITesting || LaunchOptions.current.showsTestReset
    }

    var body: some View {
        if let registration, isShown {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text(verbatim: "Test build only").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                Button { confirms = true } label: { Text(verbatim: "Reset free registrations") }
                    .buttonStyle(.belloSecondary)
                    .buttonLoading(isResetting)
                    .accessibilityIdentifier("plan.testReset.button")
                    .anchoredConfirmation(Text(verbatim: "Back to 0 of 10?"), isPresented: $confirms) {
                        Button(role: .destructive) { reset(registration) } label: { Text(verbatim: "Reset") }
                            .accessibilityIdentifier("plan.testReset.confirmButton")
                        Button(role: .cancel) {} label: { Text("common.cancel") }
                    } message: {
                        Text(verbatim: "Your clients stay. Only the free-registration count goes back to zero.")
                    }
                if failed {
                    Text(verbatim: "Could not reset. Try again.").font(Typography.meta).foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("plan.testReset.error")
                }
            }
            // A container, so the button keeps its own identifier (an identifier on a plain stack goes to each child).
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("plan.testReset")
        }
    }

    private func reset(_ registration: ClientRegistrationService) {
        isResetting = true
        failed = false
        Task {
            do {
                try await registration.resetFreeRegistrationsForTesting()
            } catch {
                failed = true
            }
            isResetting = false
        }
    }
}
#endif
