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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button { isOn.toggle() } label: {
            layout {
                Image(icon: isOn ? .checkboxChecked : .checkbox)
                    .iconFont(22)
                    .foregroundStyle(isOn ? Palette.roseText : Palette.ink2)
                text
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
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

    /// At the accessibility sizes the sentence takes the whole width under the box, so no word of it is split.
    private var layout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.row))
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
