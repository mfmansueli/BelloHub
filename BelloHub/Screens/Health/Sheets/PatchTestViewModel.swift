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

    private let clientID: UUID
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
        now: @Sendable () -> Date = { Date() },
        makeID: @Sendable () -> UUID = { UUID() }
    ) {
        self.clientID = clientID
        self.repository = repository
        self.stored = existing
        self.draft = existing.map(PatchTestDraft.init(editing:)) ?? PatchTestDraft(testedAt: now())
        self.patchTestID = existing?.id ?? makeID()
    }

    /// She opened a saved test.
    var isEditing: Bool { stored != nil }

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
            didSave = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("health.error.save"))
        }
    }
}
