//
//  TreatmentResultPicker.swift
//  BelloHub
//

import SwiftUI

/// "How did it go?": one of four fixed results as chips, one tap each with gloves on (the approved prototype; it was a
/// menu row). Optional: tapping the chosen one again clears it, and no choice reads as "Not recorded". The words
/// describe the visit, never the client.
struct TreatmentResultPicker: View {
    @Binding var result: RecordResult?
    var idPrefix = "treatmentFlow.form"

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            VisitFieldLabel(name: LocalizedStringResource("treatmentFlow.result.title").resolved(in: locale))
            TreatmentChipGroup(
                title: LocalizedStringResource("treatmentFlow.result.title").resolved(in: locale),
                options: RecordResult.choices.map(\.rawValue),
                isSelected: { $0 == result?.rawValue },
                label: { RecordResult(rawValue: $0)?.title.resolved(in: locale) ?? $0 },
                identifier: { "\(idPrefix).result.\($0)" },
                onTap: { raw in
                    let tapped = RecordResult(rawValue: raw)
                    result = tapped == result ? nil : tapped
                },
                showsTitle: false
            )
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).result")
    }
}

#Preview {
    TreatmentResultPicker(result: .constant(.good)).padding()
}
