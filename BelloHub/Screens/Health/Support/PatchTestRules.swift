//
//  PatchTestRules.swift
//  BelloHub
//

import Foundation

/// The rules of recording a patch test. Pure.
enum PatchTestRules {
    /// A patch test needs to say what was tested and the result she saw: none is chosen for her.
    static func canSave(_ draft: PatchTestDraft) -> Bool {
        draft.product.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
            && PatchTest.observationOptions.contains(draft.observedHours)
            && draft.result != nil
    }

    /// Whether an opened test would be saved differently from how it is stored: Save stays off until she changes
    /// something.
    static func changes(_ draft: PatchTestDraft, from stored: PatchTest) -> Bool {
        patchTest(from: draft, clientID: stored.clientID, id: stored.id) != stored
    }

    /// The entry the sheet saves. Empty optional text is stored as nothing, not as an empty string.
    static func patchTest(from draft: PatchTestDraft, clientID: UUID, id: UUID) -> PatchTest {
        func optional(_ text: String) -> String? {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        return PatchTest(
            id: id, clientID: clientID, testedAt: draft.testedAt, observedHours: draft.observedHours,
            product: draft.product.trimmingCharacters(in: .whitespacesAndNewlines), area: optional(draft.area),
            // `canSave` asks for a result; the careful fallback only guards a caller that skipped it.
            result: draft.result ?? .fallback, notes: optional(draft.notes)
        )
    }
}
