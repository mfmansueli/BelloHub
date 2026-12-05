//
//  ServiceBasicsSection.swift
//  BelloHub
//

import SwiftUI

/// The first card of the service form: name, price and length. The price is read the way her language writes numbers
/// (`PriceInput`) and turns coral while it is not an amount; the length is a menu because there are many choices.
/// While the service has options (D183) only the name shows: each option has its own length and price.
struct ServiceBasicsSection: View {
    @Binding var draft: ServiceDraft
    let formatters: Formatters
    /// What is wrong with the name, shown under the card; nil while it is fine or still empty.
    let nameError: LocalizedStringKey?

    @Environment(\.locale) private var locale

    private var isPriceInvalid: Bool { draft.options.isEmpty && PriceInput(draft.priceText, locale: locale).isInvalid }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ListCard(dividerInset: Spacing.md) {
                LabeledFieldRow(label: "onb.service.name") {
                    TextField(text: $draft.name, prompt: .prompt("services.editor.namePrompt")) {
                        Text("onb.service.name")
                    }
                    .accessibilityIdentifier("serviceEditor.nameField")
                }
                if draft.options.isEmpty { priceAndLength }
            }
            if let nameError {
                Text(nameError).font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("serviceEditor.nameError")
            }
            if isPriceInvalid {
                Text("services.editor.priceInvalid").font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("serviceEditor.priceError")
            }
        }
    }

    @ViewBuilder
    private var priceAndLength: some View {
        LabeledFieldRow(label: "onb.service.price") {
            PriceField(
                text: $draft.priceText, label: "onb.service.price", prompt: "onb.service.pricePrompt",
                isInvalid: isPriceInvalid
            )
            .accessibilityIdentifier("serviceEditor.priceField")
        }
        LabeledFieldRow(label: "onb.service.duration") {
            MenuRow(
                title: "onb.service.duration", selection: $draft.minutes,
                value: formatters.minutes(draft.minutes), showsTitle: false
            ) {
                ForEach(ServiceRules.durationOptions(including: draft.minutes), id: \.self) { minutes in
                    Text(verbatim: formatters.minutes(minutes)).tag(minutes)
                }
            }
            .accessibilityIdentifier("serviceEditor.durationMenu")
        }
    }
}
