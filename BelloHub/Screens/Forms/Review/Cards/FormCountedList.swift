//
//  FormCountedList.swift
//  BelloHub
//

import SwiftUI

/// The answers that added points, each with how many: where a result came from.
struct FormCountedList: View {
    let result: FormReviewContent.Result
    var title: LocalizedStringKey?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if let title { SectionHeader(title: Text(title), placement: .inline) }
            if result.counted.isEmpty {
                Text("formReview.counted.none")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("formReview.counted.none")
            } else {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(result.counted) { row($0) }
                }
            }
        }
    }

    private func row(_ row: FormReviewContent.CountedRow) -> some View {
        let points = row.points
        return HStack(spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: row.question).font(Typography.meta).foregroundStyle(Palette.ink2)
                Text(verbatim: row.answer).font(Typography.calloutStrong).foregroundStyle(Palette.ink)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(LocalizedStringResource("formReview.counted.plus", defaultValue: "+\(points)"))
                .font(Typography.calloutStrong)
                .foregroundStyle(Palette.roseText)
                .monospacedDigit()
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(LocalizedStringResource(
            "formReview.counted.spoken", defaultValue: "\(row.question), \(row.answer). Points: \(points)"
        )))
        .accessibilityIdentifier("formReview.counted.\(row.id.uuidString)")
    }
}
