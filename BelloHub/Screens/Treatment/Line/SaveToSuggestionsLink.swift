//
//  SaveToSuggestionsLink.swift
//  BelloHub
//

import SwiftUI

/// "Save to suggestions" under a word she wrote that the field does not suggest yet (MR-C16, D297): shown once, for
/// the newest word; one tap keeps it in the thing's list in What to record, ignoring it leaves the word on this visit.
struct SaveToSuggestionsLink: View {
    let viewModel: TreatmentFlowViewModel
    let field: TreatmentFormField

    var body: some View {
        if let offer = viewModel.offeredSuggestion, offer.fieldKey == field.key, !viewModel.isLocked {
            Button { viewModel.saveOfferedSuggestion() } label: {
                Label { Text("visitForm.newWord.saveToSuggestions") } icon: { Image(icon: .plus) }
            }
            .buttonStyle(.belloLink)
            .accessibilityHint(Text(verbatim: offer.word))
            .accessibilityIdentifier("visitForm.saveToSuggestions.\(field.key)")
        }
    }
}
