//
//  AccountDeletedSheet.swift
//  BelloHub
//

import SwiftUI

/// The last step of deleting an account (7.1), shown over Welcome: by now the session has ended and this iPhone is
/// wiped, so closing it (Done or a swipe) only takes her back to Welcome.
struct AccountDeletedSheet: View {
    let outcome: AccountDeletionOutcome
    let onDone: () -> Void

    @Environment(RecoveryKeyManager.self) private var recoveryKey: RecoveryKeyManager?
    @State private var keyRemoval: Bool?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    SuccessSeal(size: 64).announcesScreen("account.delete.done.title")
                    Text("account.delete.done.title").font(Typography.title).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("deleteAccount.doneTitle")
                    Text(message).font(Typography.body).foregroundStyle(Palette.ink2)
                    recoveryKeyPart
                    Button(action: onDone) { Text("account.delete.done.action") }
                        .buttonStyle(.belloPrimary)
                        .accessibilityIdentifier("deleteAccount.doneButton")
                }
                .padding(Spacing.gutter)
            }
            .background(Palette.bg)
            .navigationTitle(Text("account.delete.title"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    /// Security checklist 8: the recovery key she saved in Passwords is hers to remove; iOS asks first. When it
    /// cannot be removed from here, the line says where to delete it.
    @ViewBuilder
    private var recoveryKeyPart: some View {
        if keyRemoval == false {
            FooterNote(text: "account.delete.done.recoveryKey", icon: .key)
                .accessibilityIdentifier("deleteAccount.recoveryKeyNote")
        } else if keyRemoval == nil, let recoveryKey, recoveryKey.savedAccount != nil {
            Button { Task { keyRemoval = await recoveryKey.removeSavedKey() } } label: {
                Text("account.delete.done.removeKey")
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("deleteAccount.removeKeyButton")
        }
    }

    private var message: LocalizedStringKey {
        switch outcome {
        case .deleted: "account.delete.done.server"
        case .deletedWithoutAppleRevocation: "account.delete.done.appleRevocation"
        case .deviceOnly: "account.delete.done.deviceOnly"
        }
    }
}

#Preview {
    AccountDeletedSheet(outcome: .deleted, onDone: {})
}
