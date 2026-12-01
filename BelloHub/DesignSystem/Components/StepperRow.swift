//
//  StepperRow.swift
//  BelloHub
//

import SwiftUI

/// A row with its words and the native stepper (− +) at the end. The stepper keeps the system's size at every text
/// size; at the accessibility sizes it goes under the words, which then have the row's whole width: beside it German
/// and Portuguese titles broke inside a word ("Acompanhant-es", owner 2026-11-30, D139m). Every stepper row uses it.
struct StepperRow<Value: Strideable, Label: View>: View {
    @Binding var value: Value
    let range: ClosedRange<Value>
    /// On the stepper itself, for the UI tests.
    var identifier: String?
    /// What VoiceOver reads as the stepper's value ("2 guests").
    var spokenValue: Text?
    @ViewBuilder var label: Label

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                label.accessibilityHidden(true)
                stepper.labelsHidden()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            stepper
        }
    }

    @ViewBuilder
    private var stepper: some View {
        let control = Stepper(value: $value, in: range) { label }
            .accessibilityIdentifier(identifier ?? "")
        if let spokenValue {
            control.accessibilityValue(spokenValue)
        } else {
            control
        }
    }
}
