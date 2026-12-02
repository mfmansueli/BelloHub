//
//  PhotoPostViewModel+Signature.swift
//  BelloHub
//

import Foundation

/// Who signs the post: her name and her @, both from her profile (D143k, D143o).
extension PhotoPostViewModel {
    /// Her name or her business's.
    var name: String { profile.profile?.publicName ?? "" }

    /// Her @, nil without one.
    var handle: String? { profile.profile?.socialHandle.flatMap(SocialHandle.normalized) }

    /// Her @ has no place in the post yet, and a profile to keep it.
    var canAddHandle: Bool { handle == nil && profile.profile != nil }

    /// Keeps her @ in her profile (the same field as Account's), and the post shows it. True once it is stored.
    func saveHandle(_ text: String) async -> Bool {
        guard !isSavingHandle, let handle = SocialHandle.normalized(text), var updated = profile.profile else {
            return false
        }
        isSavingHandle = true
        handleError = nil
        defer { isSavingHandle = false }
        updated.socialHandle = handle
        do {
            try await profile.saveProfile(updated)
            showsHandle = true
            toasts.announce(SettingsToastText.saved, haptic: true)
            return true
        } catch {
            handleError = String(interface: LocalizedStringResource(
                "account.error.save",
                defaultValue: "Couldn't save your changes. Check your iPhone's storage and try again."
            ))
            return false
        }
    }

    func clearHandleError() { handleError = nil }
}
