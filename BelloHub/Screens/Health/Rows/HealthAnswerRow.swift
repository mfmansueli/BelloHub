//
//  HealthAnswerRow.swift
//  BelloHub
//

import SwiftUI

/// One answer of the health form: the question and the answer side by side only while both fit whole; otherwise the
/// answer under the question (`LabelValueLayout`, ROW-1), so a long answer never squeezes the question. One element
/// for VoiceOver ("Allergies, Fragrance").
struct HealthAnswerRow: View {
    let name: String
    let value: String
    var isAnswered = true
    let identifier: String
    var body: some View {
        LabelValueLayout(spacing: Spacing.md) {
            label
            answer
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    private var label: some View {
        Text(verbatim: name).font(Typography.body).foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var answer: some View {
        Text(verbatim: value)
            .font(isAnswered ? Typography.bodyStrong : Typography.body)
            .foregroundStyle(isAnswered ? Palette.ink : Palette.ink2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    ListCard(dividerInset: Spacing.md) {
        HealthAnswerRow(name: "Allergies", value: "Fragrance", identifier: "preview.row1")
        HealthAnswerRow(name: "Medication", value: "Not answered", isAnswered: false, identifier: "preview.row2")
    }
    .padding()
    .background(Palette.bg)
}
