//
//  FormsWording+Review.swift
//  BelloHub
//

import Foundation

extension FormsWording {
    /// "3 to 6 points", each indicator's on a form with several; without points, how many answers changed. A comparison
    /// of part of the questions says so here too, before she opens it.
    static func comparisonSummary(_ comparison: FormReviewContent.Comparison, locale: Locale) -> String {
        let summary = changes(comparison, locale: locale)
        guard !comparison.coversWholeForm else { return summary }
        return [
            summary, LocalizedStringResource("formReview.compare.partialRow").resolved(in: locale)
        ].joined(separator: " · ")
    }

    /// "3 points more than on Oct 15", with no word that says better or worse.
    static func scoreChange(_ change: Int, since day: String, locale: Locale) -> String {
        let count = abs(change)
        if change > 0 {
            return LocalizedStringResource(
                "formReview.change.more", defaultValue: "\(count) points more than on \(day)"
            ).resolved(in: locale)
        }
        if change < 0 {
            return LocalizedStringResource(
                "formReview.change.less", defaultValue: "\(count) points less than on \(day)"
            ).resolved(in: locale)
        }
        return LocalizedStringResource("formReview.change.same", defaultValue: "The same points as on \(day)")
            .resolved(in: locale)
    }

    private static func changes(_ comparison: FormReviewContent.Comparison, locale: Locale) -> String {
        guard !comparison.indicators.isEmpty else {
            let changed = comparison.changedRows.count
            return LocalizedStringResource(
                "formReview.compare.changedCount", defaultValue: "\(changed) answers changed"
            ).resolved(in: locale)
        }
        return comparison.indicators.map { indicator in
            let before = indicator.previousPoints
            let now = indicator.points
            let points = LocalizedStringResource(
                "formReview.compare.summary", defaultValue: "From \(before) to \(now) points"
            ).resolved(in: locale)
            return comparison.indicators.count > 1 ? "\(indicator.name): \(points)" : points
        }
        .joined(separator: " · ")
    }

    /// The language-dependent pieces of a review or a test.
    static func reviewWords(locale: Locale) -> FormReviewContent.Words {
        FormReviewContent.Words(
            option: { optionText(id: $0, text: $1, locale: locale) },
            number: { $0.formatted(.number.locale(locale)) },
            rangeName: { rangeName($0, at: $1, locale: locale) }
        )
    }
}
