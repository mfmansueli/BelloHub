//
//  PriceField.swift
//  BelloHub
//

import SwiftUI

/// The price of a form row (`LabeledFieldRow`, Set prices): the decimal keyboard, and the amount or its prompt on the
/// trailing edge, where the row's other values sit (the duration menu next to it), instead of floating mid-row after
/// the label column. Coral while what she typed is not a price.
struct PriceField: View {
    @Binding var text: String
    let label: Text
    let prompt: Text
    var isInvalid = false

    init(text: Binding<String>, label: LocalizedStringKey, prompt: LocalizedStringKey, isInvalid: Bool = false) {
        self.init(text: text, label: Text(label), prompt: .prompt(prompt), isInvalid: isInvalid)
    }

    /// A key for the label and a prompt that is not in the catalog: an amount in her currency ("R$ 0", the price card).
    init(text: Binding<String>, label: LocalizedStringKey, prompt: Text, isInvalid: Bool = false) {
        self.init(text: text, label: Text(label), prompt: prompt, isInvalid: isInvalid)
    }

    /// With words that are not a key: the service's name as the label, "R$ 0" in her currency as the prompt.
    init(text: Binding<String>, label: Text, prompt: Text, isInvalid: Bool = false) {
        _text = text
        self.label = label
        self.prompt = prompt.foregroundStyle(Palette.ink2)
        self.isInvalid = isInvalid
    }

    var body: some View {
        TextField(text: $text, prompt: prompt) { label }
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .foregroundStyle(isInvalid ? Palette.coralText : Palette.ink)
    }
}
