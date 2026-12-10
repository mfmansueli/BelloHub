//
//  DeleteAccountSheet.swift
//  BelloHub
//

import SwiftUI

/// The delete-account flow (7.1): first the offer to export, then the explicit confirmation, then the result. The
/// vault is cleared only after the second, destructive tap (`AccountDeletionFlow`). For an Apple account that tap
/// is the native Apple button: the fresh authorization it returns is what lets the server revoke the token (D44).
struct DeleteAccountSheet: View {
    @Bindable var viewModel: AccountViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    /// Optional so previews without a store still build; the app always provides one.
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?
    @Environment(ToastService.self) private var toasts
    @State private var showsExport = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    switch viewModel.deletion {
                    case .idle, .offeringExport: offer
                    case .confirming, .deleting: confirmation
                    case .done: ending
                    }
                }
                .padding(Spacing.gutter)
            }
            .background(Palette.bg)
            .navigationTitle(Text("account.delete.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isDone {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .cancel) { viewModel.send(.cancelled) }
                            .accessibilityIdentifier("deleteAccount.keepButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
            }
            .belloSheet(
                isPresented: $showsExport, onDismiss: { viewModel.send(.exportFinished) },
                content: { NavigationStack { ExportAllView() } }
            )
        }
        // Manage subscriptions can fail while the sheet stays open: its problem toast is drawn here (S03).
        .toastHost(inPresentation: true)
        .interactiveDismissDisabled(viewModel.isDeleting || isDone)
    }

    /// S03: the App Store sheet that does not open used to do nothing; she is told, and the button is still there.
    private func manageSubscription() async {
        guard let subscription, !(await subscription.manageSubscription()) else { return }
        toasts.show(SettingsToastText.manageSubscriptionsFailed, kind: .problem)
    }

    private var isDone: Bool {
        if case .done = viewModel.deletion { return true }
        return false
    }

    // MARK: - Steps

    private var offer: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("account.delete.offer.message").font(Typography.body).foregroundStyle(Palette.ink)
            warningCard
            if AccountRules.showsSubscriptionNotice(hasActivePlan: subscription?.hasActivePlan ?? false) {
                subscriptionLine
            }
            Button { showsExport = true } label: { Text("account.delete.exportFirst") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("deleteAccount.exportButton")
            Button(role: .destructive) { viewModel.send(.proceeded) } label: { Text("account.delete.continue") }
                .buttonStyle(.belloDestructive)
                .accessibilityIdentifier("deleteAccount.continueButton")
        }
        .task { await viewModel.loadDeletionPreviewAsync() }
    }

    /// One card for the risk (D125; three boxes in a row before): it cannot be undone, and what happens to her upcoming
    /// online visits. ENTRY-04: her clients are not left to find a closed door; she knows who will be told. S03: a
    /// failed read used to read as "no visits"; she is told it could not be checked.
    @ViewBuilder
    private var warningCard: some View {
        if let count = AccountRules.visitsToCancel(viewModel.upcomingBookingsToCancel) {
            InlineNotice(
                style: .warning, title: Text("account.delete.offer.warning"),
                message: Text(verbatim: upcomingMessage(count: count))
            )
            .accessibilityIdentifier("deleteAccount.upcomingNotice")
        } else if viewModel.upcomingBookingsUnknown {
            InlineNotice(
                style: .warning, title: "account.delete.offer.warning", message: "account.delete.upcomingUnknown.title"
            )
            .accessibilityIdentifier("deleteAccount.upcomingUnknownNotice")
        } else {
            InlineNotice(style: .warning, title: "account.delete.offer.warning")
                .accessibilityIdentifier("deleteAccount.warning")
        }
    }

    /// "2 upcoming online visits will be canceled" and who is told, as the card's message: the count has an argument,
    /// which a key cannot carry, so both sentences are resolved in her language.
    private func upcomingMessage(count: Int) -> String {
        let visits = LocalizedStringResource(
            "account.delete.upcoming.title", defaultValue: "\(count) upcoming online visits will be canceled."
        ).resolved(in: locale)
        let told = LocalizedStringResource("account.delete.upcoming.message").resolved(in: locale)
        return "\(visits)\n\(told)"
    }

    /// App Store guideline 5.1.1(v), ENTRY-03: deleting the account does not stop Apple's billing, so with a plan the
    /// sheet says so and opens her App Store subscriptions. Something to do that does not block: an action line (D125),
    /// with what to do about it visible under it as a status line, because the guideline asks that she reads it, not
    /// only VoiceOver. "Billed by Apple" is said once, by the action line (EN-34 said it twice).
    private var subscriptionLine: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ActionLine(
                text: Text("account.delete.subscription.title"), actionTitle: Text("plan.manage"),
                identifier: "deleteAccount.manageSubscriptionButton"
            ) {
                Task { await manageSubscription() }
            }
            StatusLine(text: Text("account.delete.subscription.message"), icon: .info)
                .accessibilityIdentifier("deleteAccount.subscriptionNotice")
        }
    }

    private var confirmation: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("account.delete.confirm.title").font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("deleteAccount.confirmTitle")
            Text("account.delete.confirm.message").font(Typography.body).foregroundStyle(Palette.ink)
            // L3 (docs/plans/multi-device-2026-12.md): the synced zone goes, so her other devices lose it too.
            otherDevicesLine
            if let message = viewModel.deletionErrorMessage {
                ErrorNotice(message: message).accessibilityIdentifier("deleteAccount.error")
            }
            if viewModel.requiresAppleReauthorization {
                appleConfirmation
            } else {
                // The final step: she chose to delete on the step before, so this button erases (prominent red).
                Button(role: .destructive) { Task { await viewModel.deleteAccountAsync() } } label: {
                    Text("account.delete.confirm.action")
                }
                .buttonStyle(.belloDestructiveConfirm)
                .buttonLoading(viewModel.isDeleting)
                .accessibilityIdentifier("deleteAccount.confirmButton")
            }
        }
    }

    /// With the server's count of her devices, the number; without it, the same sentence with no number (L3).
    @ViewBuilder
    private var otherDevicesLine: some View {
        if let count = AccountRules.devicesToErase(viewModel.signedInDevices) {
            Text(LocalizedStringResource(
                "account.delete.confirm.devices",
                defaultValue: "That includes the \(count) devices signed in to this account."
            ))
            .font(Typography.body).foregroundStyle(Palette.ink)
            .accessibilityIdentifier("deleteAccount.deviceCount")
        } else {
            Text("account.delete.confirm.otherDevices").font(Typography.body).foregroundStyle(Palette.ink)
                .accessibilityIdentifier("deleteAccount.otherDevices")
        }
    }

    /// The app's Sign in with Apple capsule (`AppleSignInButton`), as on Welcome. Deleting starts the moment Apple
    /// answers: the code is single-use.
    private var appleConfirmation: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("account.delete.apple.message").font(Typography.body).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("deleteAccount.appleMessage")
            if viewModel.isDeleting {
                AppleSignInProgress(
                    label: Text("account.delete.apple.deleting"), identifier: "deleteAccount.appleProgress"
                )
            } else {
                AppleSignInButton(
                    identifier: "deleteAccount.appleButton", onRequest: viewModel.prepareAppleReauthorization,
                    onCompletion: viewModel.completeAppleReauthorization
                )
                #if DEBUG
                .modifier(UITestAppleOverlay(
                    identifier: "deleteAccount.appleButton", action: viewModel.deleteWithDevStub
                ))
                #endif
            }
            if let message = viewModel.appleErrorMessage {
                // The step failed: the level 3 card, as every failed action (D125), not a bare coral line.
                ErrorNotice(message: message)
                    .accessibilityIdentifier("deleteAccount.appleButton.error")
            }
        }
    }

    /// The session is ending: Welcome replaces the app and shows `AccountDeletedSheet` with the result.
    private var ending: some View {
        ProgressView().tint(Palette.coralText).frame(maxWidth: .infinity, minHeight: 120)
    }
}
