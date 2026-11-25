//
//  OtherWorkspaceView.swift
//  BelloHub
//

import SwiftUI

/// Shown instead of the setup, the lock and the app when the Apple ID that signed in is not the one that owns the
/// workspace on this iPhone (D-B, ENTRY-ACCOUNT-03). Before this screen, a second professional loaded the first one's
/// key and saw (and overwrote) her clients. Nothing of that workspace is on screen: she leaves to sign in with the
/// owner's Apple ID (whose owner can export everything first), or erases it after a confirmation.
struct OtherWorkspaceView: View {
    @State private var viewModel: OtherWorkspaceViewModel
    private let onUseAnotherAppleID: () -> Void

    init(
        account: AccountService,
        onUseAnotherAppleID: @escaping () -> Void,
        onErased: @escaping @MainActor () async -> Void
    ) {
        _viewModel = State(initialValue: OtherWorkspaceViewModel(account: account, onErased: onErased))
        self.onUseAnotherAppleID = onUseAnotherAppleID
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                BrandMark(size: 56)
                Text("otherWorkspace.title").font(Typography.title).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("otherWorkspace.title")
                Text("otherWorkspace.message").font(Typography.body).foregroundStyle(Palette.ink)
                InlineNotice(
                    style: .info, title: "otherWorkspace.export.title", message: "otherWorkspace.export.message"
                )
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message).accessibilityIdentifier("otherWorkspace.error")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Palette.bg)
        .safeAreaInset(edge: .bottom) { actions }
        .confirmationDialog(
            Text("otherWorkspace.erase.confirmTitle"), isPresented: $viewModel.isConfirmingErase,
            titleVisibility: .visible
        ) {
            Button(role: .destructive, action: viewModel.erase) { Text("otherWorkspace.erase.confirm") }
                .accessibilityIdentifier("otherWorkspace.eraseConfirmButton")
        } message: {
            Text("otherWorkspace.erase.confirmMessage")
        }
    }

    // MARK: - Parts

    private var actions: some View {
        VStack(spacing: Spacing.sm) {
            Button(action: onUseAnotherAppleID) { Text("otherWorkspace.signOut") }
                .buttonStyle(.belloPrimary)
                .disabled(viewModel.isErasing)
                .accessibilityIdentifier("otherWorkspace.signOutButton")
            Button(action: viewModel.askToErase) {
                if viewModel.isErasing {
                    ProgressView().tint(Palette.coralText)
                } else {
                    Text("otherWorkspace.erase")
                }
            }
            .buttonStyle(.belloTertiary)
            .disabled(viewModel.isErasing)
            .accessibilityIdentifier("otherWorkspace.eraseButton")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }
}

#if DEBUG
#Preview {
    let keys = KeyManager(store: InMemoryKeyStore())
    let account = AccountService(
        vault: VaultService(repository: InMemoryClientRecordRepository()), keyManager: keys,
        keyStore: InMemoryKeyStore(), deleter: OfflineAccountDeleter()
    )
    OtherWorkspaceView(account: account, onUseAnotherAppleID: {}, onErased: {})
}
#endif
