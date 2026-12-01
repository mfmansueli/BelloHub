//
//  FormScore.swift
//  BelloHub
//

import Foundation

/// The result of one set of answers by her rules (`FormScoring.score`). Seen only by her.
struct FormScore: Hashable, Sendable {
    /// One answer that added points to an indicator: what she sees under "answers that counted".
    struct Counted: Hashable, Sendable {
        let questionID: UUID
        let optionID: UUID
        let points: Int
    }

    struct Indicator: Hashable, Sendable {
        let indicatorID: UUID
        let points: Int
        /// The most the answers could add to this indicator on the questions scored.
        let maxPoints: Int
        /// The range the points land in, and its position (0 is the first). Nil only for an indicator with no ranges,
        /// which `CustomFormRules` never saves.
        let range: FormRange?
        let rangeIndex: Int?
        /// In the form's order.
        let counted: [Counted]
    }

    /// In the form's order. Empty when the form does not score points.
    let indicators: [Indicator]

    func indicator(_ indicatorID: UUID) -> Indicator? {
        indicators.first { $0.indicatorID == indicatorID }
    }
}
