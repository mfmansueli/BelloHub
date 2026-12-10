//
//  PriceField.swift
//  BelloHub
//

import SwiftUI

/// The price of a form row (`LabeledFieldRow`): the decimal keyboard, and the amount or its prompt on the trailing
/// edge, where the row's other values sit (the duration menu next to it), instead of floating mid-row after the label
/// column. Coral while what she typed is not a price.
struct PriceField: View {
    @Binding var text: String
    let label: LocalizedStringKey
    let prompt: Text
    var isInvalid = false

    init(text: Binding<String>, label: LocalizedStringKey, prompt: LocalizedStringKey, isInvalid: Bool = false) {
        self.init(text: text, label: label, prompt: Text.prompt(prompt), isInvalid: isInvalid)
    }

    /// A prompt that is not in the catalog: an amount in her currency ("R$ 0", the price card).
    init(text: Binding<String>, label: LocalizedStringKey, prompt: Text, isInvalid: Bool = false) {
        _text = text
        self.label = label
        self.prompt = prompt
        self.isInvalid = isInvalid
    }

    var body: some View {
        TextField(text: $text, prompt: prompt) { Text(label) }
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .foregroundStyle(isInvalid ? Palette.coralText : Palette.ink)
    }
}
