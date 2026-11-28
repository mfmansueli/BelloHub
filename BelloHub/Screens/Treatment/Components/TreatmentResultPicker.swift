//
//  TreatmentResultPicker.swift
//  BelloHub
//

import SwiftUI

/// "How did it go?": one of four fixed results in the native menu row (D108: four to seven fixed options), optional
/// ("Not recorded" clears it, and is what no choice reads as). The words describe the visit, never the client.
struct TreatmentResultPicker: View {
    @Binding var result: RecordResult?
    var idPrefix = "treatmentFlow.form"

    @Environment(\.locale) private var locale

    var body: some View {
        MenuRow(
            title: "treatmentFlow.result.title", selection: $result,
            value: (result ?? .notRecorded).title.resolved(in: locale), minHeight: Spacing.gloveTarget
        ) {
            Text(RecordResult.notRecorded.title.localized(in: locale)).tag(RecordResult?.none)
            ForEach(RecordResult.choices, id: \.self) { option in
                Text(option.title.localized(in: locale)).tag(RecordResult?.some(option))
            }
        }
        .padding(.horizontal, Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityIdentifier("\(idPrefix).result")
    }
}

#Preview {
    TreatmentResultPicker(result: .constant(.good)).padding()
}
