//
//  DeleteAccountSheet.swift
//  BelloHub
//

import AuthenticationServices
import SwiftUI

/// The delete-account flow (7.1): first the offer to export, then the explicit confirmation, then the result. The
/// vault is cleared only after the second, destructive tap (`AccountDeletionFlow`). For an Apple account that tap
/// is the native Apple button: the fresh authorization it returns is what lets the server revoke the token (D44).
struct DeleteAccountSheet: View {
    @Bindable var viewModel: AccountViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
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
                        Button { viewModel.send(.cancelled) } label: { Text("account.delete.keep") }
                            .accessibilityIdentifier("deleteAccount.keepButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
            }
            .sheet(
                isPresented: $showsExport, onDismiss: { viewModel.send(.exportFinished) },
                content: { NavigationStack { ExportAllView() } }
            )
        }
        // Manage subscriptions can fail while the sheet stays open: its problem toast is drawn here (S03).
        .toastHost(inPresentation: true)
        .presentationBackground(Palette.bg)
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
            InlineNotice(style: .warning, title: "account.delete.offer.warning")
            if let count = AccountRules.visitsToCancel(viewModel.upcomingBookingsToCancel) {
                // ENTRY-04: her clients are not left to find a closed door; she knows who will be told.
                InlineNotice(
                    style: .warning,
                    title: Text(LocalizedStringResource(
                        "account.delete.upcoming.title",
                        defaultValue: "\(count) upcoming online visits will be canceled"
                    ).localized(in: locale)),
                    message: Text("account.delete.upcoming.message")
                )
                .accessibilityIdentifier("deleteAccount.upcomingNotice")
            } else if viewModel.upcomingBookingsUnknown {
                // S03: a failed read used to read as "no visits"; she is told it could not be checked.
                InlineNotice(style: .warning, title: "account.delete.upcomingUnknown.title")
                    .accessibilityIdentifier("deleteAccount.upcomingUnknownNotice")
            }
            if AccountRules.showsSubscriptionNotice(hasActivePlan: subscription?.hasActivePlan ?? false) {
                subscriptionNotice
            }
            Button { showsExport = true } label: { Text("account.delete.exportFirst") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("deleteAccount.exportButton")
            Button { viewModel.send(.proceeded) } label: { Text("account.delete.continue") }
                .buttonStyle(.belloDestructive)
                .accessibilityIdentifier("deleteAccount.continueButton")
        }
        .task { await viewModel.loadDeletionPreviewAsync() }
    }

    /// App Store guideline 5.1.1(v), ENTRY-03: deleting the account does not stop Apple's billing, so with a plan the
    /// sheet says so and opens her App Store subscriptions.
    private var subscriptionNotice: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            InlineNotice(
                style: .info, title: "account.delete.subscription.title", message: "account.delete.subscription.message"
            )
            .accessibilityIdentifier("deleteAccount.subscriptionNotice")
            Button { Task { await manageSubscription() } } label: {
                Text("plan.manage")
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("deleteAccount.manageSubscriptionButton")
        }
    }

    private var confirmation: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("account.delete.confirm.title").font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("deleteAccount.confirmTitle")
            Text("account.delete.confirm.message").font(Typography.body).foregroundStyle(Palette.ink)
            if let message = viewModel.deletionErrorMessage {
                ErrorNotice(message: message).accessibilityIdentifier("deleteAccount.error")
            }
            if viewModel.requiresAppleReauthorization {
                appleConfirmation
            } else {
                Button { Task { await viewModel.deleteAccountAsync() } } label: {
                    if viewModel.isDeleting {
                        ProgressView().tint(Palette.coralText)
                    } else {
                        Text("account.delete.confirm.action")
                    }
                }
                .buttonStyle(.belloDestructive)
                .disabled(viewModel.isDeleting)
                .accessibilityIdentifier("deleteAccount.confirmButton")
            }
        }
    }

    /// The system draws the button (label, logo, localization, right-to-left); black on light and white on dark
    /// keep it above 4.5:1, as on Welcome. Deleting starts the moment Apple answers: the code is single-use.
    private var appleConfirmation: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("account.delete.apple.message").font(Typography.body).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("deleteAccount.appleMessage")
            if viewModel.isDeleting {
                ProgressView().tint(Palette.coralText)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .accessibilityLabel(Text("account.delete.apple.deleting"))
                    .accessibilityIdentifier("deleteAccount.appleProgress")
            } else {
                SignInWithAppleButton(
                    .continue, onRequest: viewModel.prepareAppleReauthorization,
                    onCompletion: viewModel.completeAppleReauthorization
                )
                .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                .frame(height: 56)
                .accessibilityIdentifier("deleteAccount.appleButton")
                #if DEBUG
                .modifier(UITestAppleOverlay(
                    identifier: "deleteAccount.appleButton", action: viewModel.deleteWithDevStub
                ))
                #endif
            }
            if let message = viewModel.appleErrorMessage {
                Text(message)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("deleteAccount.appleButton.error")
            }
        }
    }

    /// The session is ending: Welcome replaces the app and shows `AccountDeletedSheet` with the result.
    private var ending: some View {
        ProgressView().tint(Palette.coralText).frame(maxWidth: .infinity, minHeight: 120)
    }
}
