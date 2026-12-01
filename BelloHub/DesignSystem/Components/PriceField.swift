//
//  PriceField.swift
//  BelloHub
//

import SwiftUI

/// The price of a form row (`LabeledFieldRow`): the decimal keyboard, and the amount or its "Optional" prompt on the
/// trailing edge, where the row's other values sit (the duration menu next to it), instead of floating mid-row after
/// the label column. Coral while what she typed is not a price.
struct PriceField: View {
    @Binding var text: String
    let label: LocalizedStringKey
    let prompt: LocalizedStringKey
    var isInvalid = false

    var body: some View {
        TextField(text: $text, prompt: .prompt(prompt)) { Text(label) }
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .foregroundStyle(isInvalid ? Palette.coralText : Palette.ink)
    }
}
