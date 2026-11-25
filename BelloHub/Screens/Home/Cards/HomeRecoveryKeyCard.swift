//
//  HomeRecoveryKeyCard.swift
//  BelloHub
//

import SwiftUI

/// The reminder to save the 12 words (ENTRY-ACCOUNT-14). Her records live only on this iPhone (D-C), and until now the
/// only nudge was a subtitle deep in Privacy. From her first client on it sits under the shortcuts until she confirms
/// on the Recovery key screen; "Later" puts it off for a week (`RecoveryKeyReminder`).
struct HomeRecoveryKeyCard: View {
    @Environment(RecoveryKeyService.self) private var recoveryKey: RecoveryKeyService?
    @Environment(AgendaDigestService.self) private var digest
    @Environment(MainNavigation.self) private var navigation: MainNavigation?

    var body: some View {
        if let recoveryKey, recoveryKey.showsReminder(clientCount: digest.clients.count) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                InlineNotice(style: .warning, title: "home.recoveryKey.title", message: "home.recoveryKey.message")
                HStack(spacing: Spacing.sm) {
                    Button(action: openRecoveryKey) { Text("home.recoveryKey.action") }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("home.recoveryKey.saveButton")
                    Button(action: recoveryKey.snoozeReminder) { Text("home.recoveryKey.later") }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("home.recoveryKey.laterButton")
                }
            }
            .accessibilityIdentifier("home.recoveryKey")
        }
    }

    /// More > Privacy and security > Recovery key, so Back leads where the key always lives.
    private func openRecoveryKey() {
        navigation?.morePath = [.privacy, .recoveryKey]
        navigation?.selection = .more
    }
}
