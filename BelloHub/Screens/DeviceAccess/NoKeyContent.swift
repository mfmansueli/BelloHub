//
//  NoKeyContent.swift
//  BelloHub
//

import SwiftUI

/// K22, the honest screen: no other device and no recovery key. What stays hers, what stays sealed (never deleted),
/// and the two ways on: look for the key again, or start with a new key (K23, the one confirmation on the whole path,
/// because it is the only step that cannot be undone). A new key needs Face ID and a recent sign-in (D347).
struct NoKeyContent: View {
    let onSignOut: () -> Void
    let onLookAgain: () -> Void

    @Environment(AppLockService.self) private var lock
    @Environment(DeviceApprovalService.self) private var devices
    @State private var confirms = false
    @State private var refusal: DeviceApprovalError?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("deviceAccess.noKey.title").font(Typography.title).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("noKey.title")
                Text("deviceAccess.noKey.message").font(Typography.body).foregroundStyle(Palette.ink2)
            }
            SettingsSection(title: "deviceAccess.noKey.stays") {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    item("deviceAccess.noKey.stays.page", icon: .globe)
                    item("deviceAccess.noKey.stays.bookings", icon: .calendar)
                    item("deviceAccess.noKey.stays.plan", icon: .star)
                }
            }
            SettingsSection(title: "deviceAccess.noKey.sealed") {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    item("deviceAccess.noKey.sealed.records", icon: .lock)
                    item("deviceAccess.noKey.sealed.reopen", icon: .key)
                }
            }
            if let refusal { refusalLine(refusal) }
            actions
        }
    }

    private func item(_ key: LocalizedStringKey, icon: Icon) -> some View {
        Label {
            Text(key).font(Typography.body).foregroundStyle(Palette.ink)
        } icon: {
            Image(icon: icon).foregroundStyle(Palette.ink2).accessibilityHidden(true)
        }
    }

    private var actions: some View {
        VStack(spacing: Spacing.sm) {
            Button { confirms = true } label: { Text("deviceAccess.noKey.newKey") }
                .buttonStyle(.belloPrimary)
                .disabled(lock.isAuthenticating)
                .accessibilityIdentifier("noKey.newKeyButton")
                .anchoredConfirmation(Text("deviceAccess.newKey.confirm.title"), isPresented: $confirms) {
                    Button { Task { await startWithNewKey() } } label: { Text("deviceAccess.newKey.confirm.action") }
                        .accessibilityIdentifier("noKey.confirmButton")
                    Button(role: .cancel) {} label: { Text("common.cancel") }
                } message: {
                    Text("deviceAccess.newKey.confirm.message")
                }
            Button(action: onLookAgain) { Text("deviceAccess.noKey.lookAgain") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("noKey.lookAgainButton")
        }
    }

    /// SEC-07 (D347): an old sign-in cannot change the account's key; signing in again is how the server knows it is
    /// her. Anything else: nothing changed, she can try again.
    @ViewBuilder
    private func refusalLine(_ refusal: DeviceApprovalError) -> some View {
        if refusal == .recentSignInRequired {
            ActionLine(
                text: Text("deviceAccess.recentSignIn"), tone: .attention, actionTitle: Text("deviceAccess.signOut"),
                identifier: "noKey.recentSignIn", action: onSignOut
            )
        } else {
            ActionLine(
                text: Text("formSend.error.offline"), tone: .attention, actionTitle: Text("toast.action.tryAgain"),
                identifier: "noKey.failed", action: { confirms = true }
            )
        }
    }

    private func startWithNewKey() async {
        refusal = await lock.startWithNewKey { await devices.replaceAccountKey() }
    }
}
