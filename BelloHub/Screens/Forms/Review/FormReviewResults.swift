//
//  FormReviewResults.swift
//  BelloHub
//

import SwiftUI

/// The result first (D163, F1): the first score in the big ring, with its range, what changed since the answer before
/// and her own text for the range; the other scores in smaller rings under it. A tap on a ring opens where the points
/// come from. No color says good or bad: the pink is only the forms color.
struct FormReviewResults: View {
    let content: FormReviewContent
    let gap: FormComparisonGap?
    let firstName: String
    let formatters: Formatters
    let openPoints: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            ForEach(Array(content.results.enumerated()), id: \.element.id) { index, result in
                row(result, isMain: index == 0)
            }
            if content.comparison == nil, let gap {
                Text(spoken: words(for: gap), locale: locale)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("formReview.compareGap")
            }
        }
        .padding(.top, Spacing.lg)
    }

    private func row(_ result: FormReviewContent.Result, isMain: Bool) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Spacing.md))
        return layout {
            Button(action: openPoints) {
                ring(result, size: isMain ? .large : .small)
                    .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                    .contentShape(Circle())
            }
            .buttonStyle(.belloRow)
            .accessibilityLabel(Text("formReview.points.row"))
            .accessibilityValue(Text(pointsText(result)))
            // One ring opens the sheet of every score: a second name would be the same button.
            .accessibilityIdentifier(isMain ? "formReview.pointsRow" : "formReview.pointsRow.\(result.id.uuidString)")
            resultWords(result, isMain: isMain)
        }
    }

    private func resultWords(_ result: FormReviewContent.Result, isMain: Bool) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            if content.showsIndicatorNames {
                Text(verbatim: result.name).font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            if let range = result.rangeName {
                Text(verbatim: range)
                    .font(isMain ? Typography.emphasis : Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
            }
            if let change = change(result) {
                Text(spoken: change, locale: locale)
                    .font(Typography.meta)
                    .foregroundStyle(IconTile.Area.forms.icon)
            }
            if let note = result.rangeNote {
                Text(verbatim: note).font(Typography.meta).foregroundStyle(Palette.ink2)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.result.\(result.id.uuidString)")
    }

    private func ring(_ result: FormReviewContent.Result, size: ScoreRing.Size) -> some View {
        let most = result.maxPoints
        return ScoreRing(
            points: result.points, most: most, previous: compared(result)?.previousPoints,
            caption: size == .large
                ? Text(LocalizedStringResource("formReview.ring.most", defaultValue: "of \(most)"))
                : nil,
            size: size
        )
    }

    /// The score of the answer before, only when both answers are to the whole form: on part of it the two numbers do
    /// not stand on the same ring.
    private func compared(_ result: FormReviewContent.Result) -> FormReviewContent.ComparedIndicator? {
        guard let comparison = content.comparison, comparison.coversWholeForm else { return nil }
        return comparison.indicators.first { $0.id == result.id }
    }

    private func change(_ result: FormReviewContent.Result) -> String? {
        guard let comparison = content.comparison else { return nil }
        guard let compared = compared(result) else {
            // Part of the form was compared: the same words as the line of the comparison, with that said.
            return comparison.indicators.contains { $0.id == result.id }
                ? FormsWording.comparisonSummary(comparison, locale: locale) : nil
        }
        let day = formatters.recentDay(comparison.previousDate, now: Date(), midSentence: true)
        return FormsWording.scoreChange(compared.points - compared.previousPoints, since: day, locale: locale)
    }

    private func pointsText(_ result: FormReviewContent.Result) -> LocalizedStringResource {
        let points = result.points
        let most = result.maxPoints
        return LocalizedStringResource("formReview.result.points", defaultValue: "\(points) of \(most) points")
    }

    private func words(for gap: FormComparisonGap) -> String {
        switch gap {
        case .firstAnswer:
            LocalizedStringResource(
                "formReview.compare.first",
                defaultValue: "This is \(firstName)'s first answer. The next one can be compared."
            ).resolved(in: locale)
        case .otherQuestions:
            LocalizedStringResource("formReview.compare.otherQuestions").resolved(in: locale)
        case .missingVersion:
            LocalizedStringResource("formReview.compare.missingVersion").resolved(in: locale)
        }
    }
}
