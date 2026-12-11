//
//  PatchTestViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The patch test sheet: what was tried, where, for how long the skin was watched and what happened. It records a new
/// test, or opens a saved one so she can change it, for example to note the result she read 48 hours later (CLI-05).
@MainActor
@Observable
final class PatchTestViewModel: Identifiable {
    let id = UUID()
    var draft: PatchTestDraft
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    private(set) var didSave = false

    let clientID: UUID
    /// Her products, one tap each (D188 H2.6).
    let productSuggestions: [String]
    /// The places her professions test on, one tap each.
    let placeSuggestions: [PatchTestPlace]
    private let toasts: ToastService?
    /// The draft as the sheet opened, so Close asks before dropping what she typed (C40).
    private let initialDraft: PatchTestDraft
    private let repository: any HealthRepository
    /// The saved test she opened; nil for a new one.
    private let stored: PatchTest?
    /// Made once (or the saved test's own), so saving again after a failure updates the same entry instead of adding
    /// a second one.
    private let patchTestID: UUID

    init(
        clientID: UUID,
        existing: PatchTest? = nil,
        repository: any HealthRepository,
        productSuggestions: [String] = [],
        placeSuggestions: [PatchTestPlace] = [],
        toasts: ToastService? = nil,
        now: @Sendable () -> Date = { Date() },
        makeID: @Sendable () -> UUID = { UUID() }
    ) {
        self.clientID = clientID
        self.repository = repository
        self.productSuggestions = productSuggestions
        self.placeSuggestions = placeSuggestions
        self.toasts = toasts
        self.stored = existing
        // A new test starts on "See later" (A22b, #23): just applied, nothing can be read yet, so the reminder row
        // says when at once and Save waits only for the product. See later records no outcome (CLI-05 still holds).
        let draft = existing.map(PatchTestDraft.init(editing:)) ?? {
            var fresh = PatchTestDraft(testedAt: now())
            fresh.choice = .later
            return fresh
        }()
        self.draft = draft
        self.initialDraft = draft
        self.patchTestID = existing?.id ?? makeID()
    }

    /// Something changed since the sheet opened: Close asks first, and a swipe down does not close it.
    var hasChanges: Bool { !didSave && draft != initialDraft }

    /// She opened a saved test.
    var isEditing: Bool { stored != nil }

    /// "See later" is on: when the app will remind her to read it.
    var reminderAt: Date? { PatchTestRules.reminder(for: draft) }

    var canSave: Bool {
        guard !isSaving, PatchTestRules.canSave(draft) else { return false }
        guard let stored else { return true }
        return PatchTestRules.changes(draft, from: stored)
    }

    /// Fire-and-forget entry point for the button; `saveAsync()` is what tests await.
    func save() {
        Task { await saveAsync() }
    }

    func saveAsync() async {
        guard canSave else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            try await repository.save(PatchTestRules.patchTest(from: draft, clientID: clientID, id: patchTestID))
            toasts?.showOnReturn(HealthToast.saved.text)
            didSave = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("health.error.save"))
        }
    }
}
