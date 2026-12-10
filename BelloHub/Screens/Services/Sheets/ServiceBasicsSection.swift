//
//  ServiceBasicsSection.swift
//  BelloHub
//

import SwiftUI

/// The first card of the service form: the service's name, with what is wrong with it said under the card while she
/// types. The price comes next in its own card (`PriceCard`, E1), and the length and category in the card after it.
struct ServiceBasicsSection: View {
    @Binding var draft: ServiceDraft
    /// What is wrong with the name, shown under the card; nil while it is fine or still empty.
    let nameError: LocalizedStringKey?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md) {
                LabeledFieldRow(label: "onb.service.name") {
                    TextField(text: $draft.name, prompt: .prompt("services.editor.namePrompt")) {
                        Text("onb.service.name")
                    }
                    .accessibilityIdentifier("serviceEditor.nameField")
                }
            }
            if let nameError {
                Text(nameError).font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("serviceEditor.nameError")
            }
        }
    }
}
