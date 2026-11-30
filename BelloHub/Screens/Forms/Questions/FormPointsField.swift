//
//  FormPointsField.swift
//  BelloHub
//

import SwiftUI

/// The value of one answer, from 0 to 999: typed in the number field or stepped with the system stepper's - and +.
/// The label goes over the controls when both do not fit on one line (large text, a long indicator name).
struct FormPointsField: View {
    let label: Text
    /// What VoiceOver reads for the field and the stepper ("Value for Comfortable").
    let spokenLabel: Text
    @Binding var points: Int
    let identifier: String
    @FocusState private var isFocused: Bool

    private var clamped: Binding<Int> {
        Binding { points } set: { points = min(max($0, 0), CustomFormRules.maxOptionPoints) }
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.sm) {
                title.frame(maxWidth: .infinity, alignment: .leading)
                controls
            }
            VStack(alignment: .leading, spacing: Spacing.sm) {
                title
                controls
            }
        }
    }

    private var title: some View {
        label
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(true)
    }

    private var controls: some View {
        HStack(spacing: Spacing.sm) {
            TextField(value: clamped, format: .number) { spokenLabel }
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .focused($isFocused)
                .frame(minWidth: 64, maxWidth: 88, minHeight: Spacing.touchTarget)
                .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                .fieldBorder(focused: isFocused)
                .accessibilityIdentifier(identifier)
            Stepper(value: clamped, in: 0...CustomFormRules.maxOptionPoints) { spokenLabel }
                .labelsHidden()
                .accessibilityIdentifier("\(identifier).stepper")
        }
        .fixedSize()
    }
}
