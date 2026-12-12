//
//  ProfessionEditViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Account, Profession (MR-A2, D330): the professions she chose in the setup, changed in the same checked list. A
/// setting, so each tap saves (R3) and says "Profession saved"; the last one cannot be unchecked, and the list says so
/// under it. The choice shapes the record fields and quick answers suggested from now on; her services, tags and
/// records never change.
@MainActor
@Observable
final class ProfessionEditViewModel {
    private(set) var selection: [ProfessionID]
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    /// She tried to uncheck the only profession left.
    private(set) var needsOne = false

    private let profile: ProfileService
    private let toasts: ToastService?

    init(profile: ProfileService, toasts: ToastService? = nil) {
        self.profile = profile
        self.toasts = toasts
        selection = profile.profile?.professions ?? []
    }

    // MARK: - Reading

    func isSelected(_ id: ProfessionID) -> Bool { selection.contains(id) }

    // MARK: - Actions

    /// Checks or unchecks one, then saves; a failed save puts the list back and says so.
    func toggle(_ id: ProfessionID) {
        Task { await toggleAsync(id) }
    }

    func toggleAsync(_ id: ProfessionID) async {
        guard !isSaving else { return }
        var next = selection
        if let index = next.firstIndex(of: id) {
            guard next.count > 1 else {
                needsOne = true
                return
            }
            next.remove(at: index)
        } else {
            next.append(id)
        }
        needsOne = false
        errorMessage = nil
        let previous = selection
        selection = next
        if await !save(next) { selection = previous }
    }

    // MARK: - Private

    private func save(_ professions: [ProfessionID]) async -> Bool {
        guard var updated = profile.profile else { return false }
        isSaving = true
        defer { isSaving = false }
        updated.professions = professions
        do {
            try await profile.saveProfile(updated)
            toasts?.show(String(interface: "profession.saved"))
            return true
        } catch {
            errorMessage = String(interface: "profession.saveError")
            return false
        }
    }
}
