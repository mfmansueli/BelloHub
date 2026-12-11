//
//  TickBoxRow.swift
//  BelloHub
//

import SwiftUI

/// A square box and the sentence it confirms. The system has no tick box on iPhone, and a switch would read as a
/// setting; a switch is what assistive technologies meet, with its On and Off.
struct TickBoxRow: View {
    let text: Text
    @Binding var isOn: Bool
    var identifier: String?
    /// The sentence is what is agreed to (a consent's ticks, F9e): body size in ink, not a footnote.
    var isProminent = false

    var body: some View {
        Button { isOn.toggle() } label: {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
                Image(icon: isOn ? .checkboxChecked : .checkbox)
                    .iconFont(isProminent ? 26 : 22)
                    .foregroundStyle(isOn ? Palette.roseText : Palette.ink2)
                text
                    .font(isProminent ? Typography.body : Typography.footnote)
                    .foregroundStyle(isProminent ? Palette.ink : Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityRepresentation { Toggle(isOn: $isOn) { text } }
        .accessibilityIdentifier(identifier ?? "")
    }
}

#if DEBUG
#Preview {
    @Previewable @State var isOn = true
    TickBoxRow(text: Text(verbatim: "I have the permission of the person in the photo to publish."), isOn: $isOn)
        .padding()
        .background(Palette.bg)
}
#endif
