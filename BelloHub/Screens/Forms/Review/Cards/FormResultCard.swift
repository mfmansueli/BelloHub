//
//  FormResultCard.swift
//  BelloHub
//

import SwiftUI

/// The result of one indicator by **her** rules (FORMS-C, D133): "Result: <her range> · 7 of 12 points", her own text
/// for that range when she wrote one, a bar of the points against the most they can reach, her ranges in order, and
/// the answers that counted with their points. Only she sees it; the client's page never shows points or results.
/// No color says good or bad: the bar is the brand's accent whatever the range.
struct FormResultCard: View {
    let result: FormReviewContent.Result
    /// The form has several indicators: the card says which one it is.
    let showsName: Bool
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if showsName {
                Text(verbatim: result.name)
                    .font(Typography.footnoteStrong)
                    .foregroundStyle(Palette.ink2)
            }
            Text(headline)
                .font(Typography.subtitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let note = result.rangeNote { yourText(note) }
            bar
            Text(rangesLine)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            Divider().overlay(Palette.hairline)
            counted
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.card)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formReview.result.\(result.id.uuidString)")
    }

    // MARK: - Sections

    private func yourText(_ note: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text("formReview.result.yourText")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
            Text(verbatim: note)
                .font(Typography.callout)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.row)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.tile))
        .accessibilityElement(children: .combine)
    }

    private var bar: some View {
        let points = result.points
        let most = result.maxPoints
        return ProgressView(value: Double(min(points, max(most, 1))), total: Double(max(most, 1)))
            .tint(Palette.action)
            .accessibilityLabel(Text(LocalizedStringResource(
                "formReview.result.points", defaultValue: "\(points) of \(most) points"
            )))
    }

    private var counted: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("formReview.counted.title")
                .font(Typography.footnoteStrong)
                .foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            if result.counted.isEmpty {
                Text("formReview.counted.none")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
            }
            ForEach(result.counted) { row in
                countedRow(row)
            }
        }
    }

    private func countedRow(_ row: FormReviewContent.CountedRow) -> some View {
        let points = row.points
        return HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: row.question)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: row.answer)
                    .font(Typography.callout)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(LocalizedStringResource("formReview.counted.plus", defaultValue: "+\(points)"))
                .font(Typography.calloutStrong)
                .foregroundStyle(Palette.roseText)
                .monospacedDigit()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringResource(
            "formReview.counted.spoken",
            defaultValue: "\(row.question), \(row.answer). Points: \(points)"
        )))
    }

    // MARK: - Words

    private var headline: LocalizedStringResource {
        let range = result.rangeName ?? ""
        let points = result.points
        let most = result.maxPoints
        return LocalizedStringResource(
            "formReview.result.headline", defaultValue: "Result: \(range) · \(points) of \(most) points"
        )
    }

    /// "Your ranges: Calm 0–3 · Needs hydration 4–7 · Sensitised 8 or more".
    private var rangesLine: LocalizedStringResource {
        let list = result.ranges.map { line -> String in
            let lower = line.lower
            guard let upper = line.upper else {
                return LocalizedStringResource(
                    "formReview.result.rangeOrMore", defaultValue: "\(line.name) \(lower) or more"
                ).resolved(in: locale)
            }
            return LocalizedStringResource(
                "formReview.result.rangeBounds", defaultValue: "\(line.name) \(lower)–\(upper)"
            ).resolved(in: locale)
        }
        .joined(separator: " · ")
        return LocalizedStringResource("formReview.result.ranges", defaultValue: "Your ranges: \(list)")
    }
}
