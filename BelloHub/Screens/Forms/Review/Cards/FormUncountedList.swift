//
//  FormUncountedList.swift
//  BelloHub
//

import SwiftUI

/// The questions that could have added points and did not: an answer worth zero says "+0", a question left empty says
/// "No answer", so the two never look alike.
struct FormUncountedList: View {
    let result: FormReviewContent.Result
    @Environment(\.locale) private var locale

    var body: some View {
        if !result.uncounted.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.row) {
                SectionHeader(title: Text("formReview.uncounted.title"), placement: .inline)
                ListCard(dividerInset: Spacing.md) {
                    ForEach(result.uncounted) { row($0) }
                }
            }
        }
    }

    private func row(_ row: FormReviewContent.UncountedRow) -> some View {
        let zero = 0
        return HStack(spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: row.question).font(Typography.meta).foregroundStyle(Palette.ink2)
                Text(verbatim: row.answer ?? none).font(Typography.calloutStrong).foregroundStyle(Palette.ink)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if row.answer != nil {
                Text(LocalizedStringResource("formReview.counted.plus", defaultValue: "+\(zero)"))
                    .font(Typography.calloutStrong)
                    .foregroundStyle(Palette.ink2)
                    .monospacedDigit()
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: spoken(row)))
        .accessibilityIdentifier("formReview.uncounted.\(row.id.uuidString)")
    }

    private var none: String { LocalizedStringResource("formReview.noAnswer").resolved(in: locale) }

    private func spoken(_ row: FormReviewContent.UncountedRow) -> String {
        let zero = 0
        guard let answer = row.answer else { return "\(row.question), \(none)" }
        return LocalizedStringResource(
            "formReview.counted.spoken", defaultValue: "\(row.question), \(answer). Points: \(zero)"
        ).resolved(in: locale)
    }
}
