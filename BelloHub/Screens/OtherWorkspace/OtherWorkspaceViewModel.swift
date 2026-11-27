//
//  OtherWorkspaceViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the screen a second Apple ID sees on an iPhone that holds another professional's workspace
/// (D-B): leave and sign in with the Apple ID that owns it, or erase that workspace after an explicit confirmation and
/// start her own. Nothing of the other workspace is read here; erasing never needs its keys.
@MainActor
@Observable
final class OtherWorkspaceViewModel {
    var isConfirmingErase = false
    private(set) var isErasing = false
    private(set) var errorMessage: String?

    private let account: AccountService
    private let onErased: @MainActor () async -> Void

    init(account: AccountService, onErased: @escaping @MainActor () async -> Void) {
        self.account = account
        self.onErased = onErased
    }

    // MARK: - Erase

    func askToErase() {
        errorMessage = nil
        isConfirmingErase = true
    }

    /// Fire-and-forget entry point for the confirmation button (CLAUDE.md section 2).
    func erase() {
        Task { await eraseAsync() }
    }

    /// What the screen after the erase (the setup) says once (docs/plans/toasts.md S67). Never with Undo: the erase is
    /// confirmed and cannot be reversed. `RootView` shows it after the stage change, because a toast raised here
    /// would be cleared by that change (a toast never crosses stages).
    static var erasedToast: String {
        String(interface: LocalizedStringResource(
            "toast.otherWorkspace.erased", defaultValue: "Erased · you're starting fresh"
        ))
    }

    func eraseAsync() async {
        guard !isErasing else { return }
        isErasing = true
        errorMessage = nil
        defer { isErasing = false }
        do {
            try await account.eraseWorkspaceOnThisIPhone()
            await onErased()
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "otherWorkspace.erase.error",
                defaultValue: "Could not erase the other workspace. Try again."
            ))
        }
    }
}
