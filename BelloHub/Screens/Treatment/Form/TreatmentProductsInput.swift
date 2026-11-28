//
//  TreatmentProductsInput.swift
//  BelloHub
//

import SwiftUI

/// "Products used" (D108): one row with what she used ("Serum A + Mask", or "3 products") that pushes her products
/// to tick, with search once they are many and "New product" first (`OptionAddSheet`: used this time, or saved to her
/// product list), which comes back ticked. The answer is still stored as lines (`TreatmentAnswerFormat`); a product
/// written on this record that is not on her list (dictated, typed before) shows ticked among them. Her products offer
/// Edit and Delete in the list, as on Products (`editing`, owner 2026-11-28).
struct TreatmentProductsInput: View {
    let title: String
    @Binding var value: String
    /// The names in her product list, then the ones her profession uses most.
    let suggestions: [String]
    let idPrefix: String
    /// "New product" (with the choice to save it to her list); nil leaves it out (the review's edit).
    var onAdd: ((String, Bool) -> Void)?
    var editing: TreatmentOptionEditing?

    @Environment(\.locale) private var locale

    private var items: [String] { TreatmentAnswerFormat.items(value) }

    private var options: [String] { TreatmentChoiceLayout.options(suggestions, including: items) }

    var body: some View {
        TreatmentOptionPicker(
            title: title, options: options, selection: .multiple(selection), identifier: idPrefix,
            listPrefix: "\(idPrefix).product", addTitle: "products.new",
            addSheetTitle: Text(spoken: LocalizedStringResource(
                "optionAdd.title", defaultValue: "Add to \(title)"
            ), locale: locale),
            onAdd: onAdd,
            editing: editing,
            count: { count in
                LocalizedStringResource("treatmentFlow.products.count", defaultValue: "\(count) products")
            }
        )
    }

    private var selection: Binding<Set<String>> {
        let options = options
        return Binding(
            get: { TreatmentChoiceLayout.checked(options, current: items) },
            set: { chosen in
                value = TreatmentAnswerFormat.join(
                    TreatmentChoiceLayout.choosing(chosen, current: items, order: options)
                )
            }
        )
    }
}
