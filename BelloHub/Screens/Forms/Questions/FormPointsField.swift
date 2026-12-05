//
//  FormPointsField.swift
//  BelloHub
//

import SwiftUI

/// The value of one answer, from 0 to 999: typed in the number field or stepped with the system stepper's - and +.
/// The label goes over the controls when both do not fit on one line (large text, a long indicator name). With no label
/// the number and its - and + stand at the end of an answer's row (D163, F5).
struct FormPointsField: View {
    let label: Text?
    /// What VoiceOver reads for the field and the stepper ("Value for Comfortable").
    let spokenLabel: Text
    @Binding var points: Int
    let identifier: String
    @FocusState private var isFocused: Bool
    @Environment(\.locale) private var locale

    private var clamped: Binding<Int> {
        Binding { points } set: { points = min(max($0, 0), CustomFormRules.maxOptionPoints) }
    }

    var body: some View {
        if let label {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.sm) {
                    title(label).frame(maxWidth: .infinity, alignment: .leading)
                    controls(minWidth: 64)
                }
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    title(label)
                    controls(minWidth: 64)
                }
            }
        } else {
            controls(minWidth: 44)
        }
    }

    private func title(_ label: Text) -> some View {
        label
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(true)
    }

    private func controls(minWidth: CGFloat) -> some View {
        HStack(spacing: Spacing.sm) {
            field(minWidth: minWidth)
            Stepper(value: clamped, in: 0...CustomFormRules.maxOptionPoints) { spokenLabel }
                .labelsHidden()
                .accessibilityIdentifier("\(identifier).stepper")
        }
        .fixedSize()
    }

    private func field(minWidth: CGFloat) -> some View {
        // A field's format has its own locale: without the screen's, Arabic showed other digits here (D124).
        TextField(value: clamped, format: .number.locale(locale)) { spokenLabel }
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .font(Typography.bodyStrong)
            .foregroundStyle(Palette.ink)
            .focused($isFocused)
            .frame(minWidth: minWidth, maxWidth: 88, minHeight: Spacing.touchTarget)
            .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
            .fieldBorder(focused: isFocused)
            .accessibilityIdentifier(identifier)
    }
}
