//
//  FormResultCard.swift
//  BelloHub
//

import SwiftUI

/// A result by her own rules: the range it lands in, the points, and her own text for that range. No color says good
/// or bad, and nothing is a diagnosis: the names are hers.
struct FormResultCard: View {
    let result: FormReviewContent.Result
    /// The form has several indicators: the card says which one it is.
    let showsName: Bool
    var eyebrow: LocalizedStringKey = "formReview.result.title"
    /// Her own text for the range: on an answer, not in a test (1P).
    var showsNote = true
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Group {
                if showsName { Text(verbatim: result.name) } else { Text(eyebrow) }
            }
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            if let range = result.rangeName {
                Text(verbatim: range)
                    .font(Typography.subtitle)
                    .foregroundStyle(Palette.ink)
            }
            Text(points)
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
            bar
            if showsNote, let note = result.rangeNote {
                Text(LocalizedStringResource("formReview.result.yourText", defaultValue: "Your text: \(note)"))
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.card)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.result.\(result.id.uuidString)")
    }

    private var bar: some View {
        let most = max(result.maxPoints, 1)
        return ProgressView(value: Double(min(result.points, most)), total: Double(most))
            .tint(Palette.action)
            .accessibilityHidden(true)
    }

    private var points: LocalizedStringResource {
        let points = result.points
        let most = result.maxPoints
        return LocalizedStringResource("formReview.result.points", defaultValue: "\(points) of \(most) points")
    }
}
