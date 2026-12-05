//
//  NumberStepper.swift
//  BelloHub
//

import SwiftUI

/// The − and + of a number field in the open row (D163, R6), for a number she would rather not type with gloves on.
struct NumberStepper: View {
    @Binding var text: String
    let unit: String?
    let name: String
    let identifier: String

    @Environment(\.locale) private var locale

    var body: some View {
        Stepper {
            Text(verbatim: [text, unit ?? ""].filter { !$0.isEmpty }.joined(separator: " "))
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
        } onIncrement: {
            text = NumberSteps.stepped(text, by: 1, locale: locale)
        } onDecrement: {
            text = NumberSteps.stepped(text, by: -1, locale: locale)
        }
        .frame(minHeight: Spacing.gloveTarget)
        .accessibilityLabel(Text(verbatim: name))
        .accessibilityValue(Text(verbatim: text))
        .accessibilityIdentifier(identifier)
    }
}
