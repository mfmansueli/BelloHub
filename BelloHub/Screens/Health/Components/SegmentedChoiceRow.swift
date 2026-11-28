//
//  SegmentedChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// Two or three short peer options (D108 rule 3): the title above a native segmented control, which VoiceOver reads as
/// one control with its selected value. At the accessibility text sizes the segments would cut their words, so the
/// same choice becomes the inline menu row (`MenuRow`), which grows with the text (as `ClientRecordSectionPicker`
/// does). `Value` may be optional, for a choice that starts with none made: no segment is selected then.
struct SegmentedChoiceRow<Value: Hashable>: View {
    let title: LocalizedStringResource
    @Binding var selection: Value
    let options: [Value]
    let label: (Value) -> String
    /// On the control (the segmented picker or the menu row).
    let identifier: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            MenuRow(title: title, selection: $selection, value: label(selection), titleFont: Typography.body) {
                choices
            }
            .accessibilityIdentifier(identifier)
            .padding(.horizontal, Spacing.md)
            .belloCard(cornerRadius: Radius.tile)
        } else {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                // VoiceOver reads the segments one by one ("24 hr, 1 of 3"): the title before them says what for.
                Text(spoken: title, locale: locale).font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                Picker(selection: $selection) { choices } label: { Text(title.localized(in: locale)) }
                    .pickerStyle(.segmented)
                    .frame(minHeight: Spacing.touchTarget)
                    .accessibilityIdentifier(identifier)
            }
        }
    }

    private var choices: some View {
        ForEach(options, id: \.self) { option in
            Text(verbatim: label(option)).tag(option)
        }
    }
}
