//
//  FormComparisonCard.swift
//  BelloHub
//

import SwiftUI

/// "Compare with the previous one" (FORMS-C, D133): the client's previous compatible answer (its date and version),
/// the points per indicator then → now with her range names, and each shared question with its answer then → now
/// ("Same: …" when nothing moved). Counted only on the questions both versions share; when that is not the whole form
/// it says so ("Only on the 5 of 6 questions both versions have"). A comparison, never a verdict.
struct FormComparisonCard: View {
    let comparison: FormReviewContent.Comparison
    let showsIndicatorNames: Bool
    let formatters: Formatters
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            previousRow
            if !comparison.coversWholeForm { partialNote }
            ForEach(comparison.indicators) { indicator in
                indicatorCard(indicator)
            }
            answers
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formReview.compare")
    }

    // MARK: - Sections

    private var previousRow: some View {
        let version = comparison.previousVersion
        return HStack(alignment: .center, spacing: Spacing.row) {
            Text(verbatim: "\(formatters.shortDate(comparison.previousDate)) · \(versionText(version))")
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            if comparison.previousIsReviewed {
                StatusChip(label: "clientRecord.timeline.reviewed", style: StatusPalette.completed)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .belloCard(cornerRadius: Radius.card)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.compare.previous")
    }

    private var partialNote: some View {
        let shared = comparison.sharedCount
        let total = comparison.questionCount
        return Text(LocalizedStringResource(
            "formReview.compare.partial",
            defaultValue: "Counting only the \(shared) of \(total) questions in both versions."
        ))
        .font(Typography.footnote)
        .foregroundStyle(Palette.ink2)
        .fixedSize(horizontal: false, vertical: true)
        // Inset like the notes under other cards: flush with the card's edge, an Arabic line's first mark (the
        // damma over its first letter) drew past the column at AX3.
        .padding(.horizontal, Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("formReview.compare.partial")
    }

    private func indicatorCard(_ indicator: FormReviewContent.ComparedIndicator) -> some View {
        let before = indicator.previousPoints
        let now = indicator.points
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            if showsIndicatorNames {
                Text(verbatim: indicator.name)
                    .font(Typography.footnoteStrong)
                    .foregroundStyle(Palette.ink2)
            }
            Text(LocalizedStringResource("formReview.compare.points", defaultValue: "\(before) → \(now) points"))
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
            if let from = indicator.previousRange, let to = indicator.range {
                Text(LocalizedStringResource(
                    "formReview.compare.ranges", defaultValue: "\(BidiIsolate.wrap(from)) → \(BidiIsolate.wrap(to))"
                ))
                .font(Typography.callout)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            }
            if let total = indicator.wholeTotal {
                let version = comparison.version
                Text(LocalizedStringResource(
                    "formReview.compare.wholeTotal",
                    defaultValue: "With the new questions in version \(version), today's total is \(total)."
                ))
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.card)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.compare.indicator.\(indicator.id.uuidString)")
    }

    private var answers: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(comparison.rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 { Divider().overlay(Palette.hairline) }
                answerRow(row)
            }
        }
        .belloCard(cornerRadius: Radius.card)
    }

    private func answerRow(_ row: FormReviewContent.ComparedRow) -> some View {
        let none = LocalizedStringResource("formReview.noAnswer").resolved(in: locale)
        let before = row.before ?? none
        let after = row.after ?? none
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: row.question)
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            Group {
                if row.isSame {
                    Text(LocalizedStringResource("formReview.compare.same", defaultValue: "Same: \(after)"))
                        .foregroundStyle(Palette.ink)
                } else {
                    Text(LocalizedStringResource(
                        "formReview.compare.changed",
                        defaultValue: "\(BidiIsolate.wrap(before)) → \(BidiIsolate.wrap(after))"
                    ))
                    .foregroundStyle(Palette.ink)
                    .fontWeight(.semibold)
                }
            }
            .font(Typography.callout)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringResource(
            "formReview.compare.spoken", defaultValue: "\(row.question). Before: \(before). Now: \(after)."
        )))
        .accessibilityIdentifier("formReview.compare.answer.\(row.id.uuidString)")
    }

    private func versionText(_ version: Int) -> String {
        LocalizedStringResource("clientRecord.timeline.version", defaultValue: "Version \(version)")
            .resolved(in: locale)
    }
}
