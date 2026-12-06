//
//  PatchTestRules.swift
//  BelloHub
//

import Foundation

/// The rules of recording a patch test. Pure.
enum PatchTestRules {
    /// How many of her products and of her profession's places the sheet offers as one-tap chips.
    static let maximumSuggestions = 6

    /// A patch test needs to say what was tested, and either the result she saw or "See later": none is chosen for
    /// her.
    static func canSave(_ draft: PatchTestDraft) -> Bool {
        draft.product.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
            && PatchTest.observationOptions.contains(draft.observedHours)
            && (draft.result != nil || draft.seesLater)
    }

    /// Whether an opened test would be saved differently from how it is stored: Save stays off until she changes
    /// something.
    static func changes(_ draft: PatchTestDraft, from stored: PatchTest) -> Bool {
        patchTest(from: draft, clientID: stored.clientID, id: stored.id) != stored
    }

    /// The entry the sheet saves. Empty optional text is stored as nothing, not as an empty string. "See later" stores
    /// no result: the test waits until she notes one.
    static func patchTest(from draft: PatchTestDraft, clientID: UUID, id: UUID) -> PatchTest {
        func optional(_ text: String) -> String? {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        return PatchTest(
            id: id, clientID: clientID, testedAt: draft.testedAt, observedHours: draft.observedHours,
            product: draft.product.trimmingCharacters(in: .whitespacesAndNewlines), area: optional(draft.area),
            result: draft.seesLater ? nil : draft.result, notes: optional(draft.notes)
        )
    }

    /// When the app reminds her to read a test saved with "See later": the end of the watch time. Nil when the draft
    /// has a result.
    static func reminder(for draft: PatchTestDraft) -> Date? {
        guard draft.seesLater else { return nil }
        return draft.testedAt.addingTimeInterval(TimeInterval(draft.observedHours * 3_600))
    }

    /// Her products as one-tap chips (D188 H2.6): their names, once each, in her order, at most `maximumSuggestions`.
    static func productSuggestions(_ products: [Product]) -> [String] {
        var seen = Set<String>()
        return products.sorted { $0.position < $1.position }
            .map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
            .prefix(maximumSuggestions).map(\.self)
    }

    /// The places her professions test on, once each, in the order of her professions.
    static func placeSuggestions(for professions: [ProfessionID]) -> [PatchTestPlace] {
        var seen = Set<PatchTestPlace>()
        let places = (professions.isEmpty ? [.other] : professions).flatMap(PatchTestPlace.places(for:))
        return places.filter { seen.insert($0).inserted }.prefix(maximumSuggestions).map(\.self)
    }

    /// The test opened from Waiting has been watched to the end: the sheet asks for the result.
    static func isReadyToRead(_ patchTest: PatchTest, now: Date) -> Bool {
        patchTest.isWaiting && patchTest.checkAt <= now
    }
}
