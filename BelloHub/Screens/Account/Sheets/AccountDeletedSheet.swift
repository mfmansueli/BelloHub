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

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    SuccessSeal(size: 64).announcesScreen("account.delete.done.title")
                    Text("account.delete.done.title").font(Typography.title).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("deleteAccount.doneTitle")
                    Text(message).font(Typography.body).foregroundStyle(Palette.ink2)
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
        .presentationBackground(Palette.bg)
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
