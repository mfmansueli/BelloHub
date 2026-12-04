//
//  HealthAnswerRow.swift
//  BelloHub
//

import SwiftUI

/// One answer of the health form on its line, as the answers of her own forms (D163, `FormAnswerLineRow`): the question
/// and, under it, the answer; a hollow dot and the quieter ink where there is none. One element for VoiceOver
/// ("Allergies, Fragrance").
struct HealthAnswerRow: View {
    let name: String
    let value: String
    var isAnswered = true
    var isLast = false
    let identifier: String

    var body: some View {
        TimelineRow(dot: isAnswered ? .area(.clients) : .hollow, isLast: isLast) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: name).font(Typography.meta).foregroundStyle(Palette.ink2)
                if !value.isEmpty {
                    Text(verbatim: value)
                        .font(Typography.bodyStrong)
                        .foregroundStyle(isAnswered ? Palette.ink : Palette.ink2)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(identifier)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        HealthAnswerRow(name: "Allergies", value: "Fragrance", identifier: "preview.row1")
        HealthAnswerRow(
            name: "Medication", value: "Not answered", isAnswered: false, isLast: true, identifier: "preview.row2"
        )
    }
    .padding()
    .background(MistBackdrop())
}
#endif
