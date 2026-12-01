//
//  TreatmentResultPicker.swift
//  BelloHub
//

import SwiftUI

/// "How did it go?": one of four fixed results as chips, one tap each with gloves on (the approved prototype; it was a
/// menu row). Optional: tapping the chosen one again clears it, and no choice reads as "Not recorded". The words
/// describe the visit, never the client. The section header above ("How it went") names it, so it shows no label of
/// its own (D139b: a title once); "How did it go?" stays its VoiceOver name.
struct TreatmentResultPicker: View {
    @Binding var result: RecordResult?
    var idPrefix = "treatmentFlow.form"

    @Environment(\.locale) private var locale

    var body: some View {
        OptionChipsPicker(
            title: Text("treatmentFlow.result.title"),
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
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(idPrefix).result")
    }
}

#Preview {
    TreatmentResultPicker(result: .constant(.good)).padding()
}
