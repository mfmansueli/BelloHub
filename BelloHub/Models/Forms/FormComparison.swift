//
//  FormComparison.swift
//  BelloHub
//

import Foundation

/// Two answers to the same form side by side, counted **only on the questions both versions share** (same question,
/// same kind, same answers with the same values), so a question added in version 2 never looks like a change
/// (`FormScoring.compare`).
struct FormComparison: Hashable, Sendable {
    struct Indicator: Hashable, Sendable {
        let indicatorID: UUID
        let points: Int
        let previousPoints: Int
        /// The most the shared questions could add.
        let maxPoints: Int

        var change: Int { points - previousPoints }
    }

    /// In the current version's order.
    let sharedQuestionIDs: [UUID]
    /// The shared questions whose answer is not the same as before.
    let changedQuestionIDs: [UUID]
    /// Indicators both versions have, in the current version's order.
    let indicators: [Indicator]
    /// Every question of both versions is shared: the comparison is the whole form, not a part of it.
    let coversWholeForm: Bool
}
