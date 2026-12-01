//
//  HealthAnswerRow.swift
//  BelloHub
//

import SwiftUI

/// One answer of the health form on the shared label · value row (`LabeledValueRow`, D139a): the question and the
/// answer side by side only while both fit whole, so a long answer never squeezes the question. One element for
/// VoiceOver ("Allergies, Fragrance").
struct HealthAnswerRow: View {
    let name: String
    let value: String
    var isAnswered = true
    let identifier: String
    var body: some View {
        LabeledValueRow(label: Text(verbatim: name)) {
            // An unanswered question says so in the quieter ink.
            Text(verbatim: value).foregroundStyle(isAnswered ? Palette.ink : Palette.ink2)
        }
        .accessibilityIdentifier(identifier)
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
