//
//  FormTestRun+Points.swift
//  BelloHub
//

import Foundation

/// What the end of a test says about the points.
extension FormTestRun {
    /// The ranges of the form that no answers can reach, by their names.
    static func unreachedRanges(of form: CustomForm, locale: Locale) -> [String] {
        guard form.scoresPoints else { return [] }
        return form.indicators.flatMap { indicator in
            let most = FormScoring.maxPoints(for: indicator.id, in: form.questions)
            let unreached = CustomFormRules.unreachableRangeIDs(indicator.ranges, maxPoints: most)
            return FormScoring.sortedRanges(indicator.ranges).enumerated()
                .filter { unreached.contains($0.element.id) }
                .map { FormsWording.rangeName($0.element, at: $0.offset, locale: locale) }
        }
    }
}
