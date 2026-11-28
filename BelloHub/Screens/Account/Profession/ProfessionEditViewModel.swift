//
//  ProfessionEditViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Account, Profession (D115): the professions she chose in the setup, changed with the same cards. The choice shapes
/// the suggestions from now on (services, tags, record fields offered later); nothing she already has changes.
@MainActor
@Observable
final class ProfessionEditViewModel {
    private(set) var selection: [ProfessionID]
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    private let profile: ProfileService
    private let toasts: ToastService?

    init(profile: ProfileService, toasts: ToastService? = nil) {
        self.profile = profile
        self.toasts = toasts
        selection = profile.profile?.professions ?? []
    }

    // MARK: - Reading

    func isSelected(_ id: ProfessionID) -> Bool { selection.contains(id) }

    /// At least one, and something changed.
    var canSave: Bool {
        !selection.isEmpty && Set(selection) != Set(profile.profile?.professions ?? []) && !isSaving
    }

    // MARK: - Actions

    func toggle(_ id: ProfessionID) {
        if let index = selection.firstIndex(of: id) {
            selection.remove(at: index)
        } else {
            selection.append(id)
        }
        errorMessage = nil
    }

    /// Saves the professions on her profile. False (with a message) when the vault could not take it.
    @discardableResult
    func saveAsync() async -> Bool {
        guard canSave, var updated = profile.profile else { return false }
        isSaving = true
        defer { isSaving = false }
        updated.professions = selection
        do {
            try await profile.saveProfile(updated)
            toasts?.show(String(localized: "profession.saved"))
            return true
        } catch {
            errorMessage = String(localized: "profession.saveError")
            return false
        }
    }
}
