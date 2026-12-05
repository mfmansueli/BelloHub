//
//  AddLinkButton.swift
//  BelloHub
//

import SwiftUI

/// "+ Add question" under the card it adds to: a text button of its own, centered, as the approved drawings have it
/// (1H, 1I, 1K, 7E). Between cards it takes the place of the next one, as a dashed outline (D163, F5). An add row
/// inside a list is `AddRowLabel`.
struct AddLinkButton: View {
    let title: LocalizedStringKey
    let identifier: String
    var isDashed = false
    let action: () -> Void

    private static let dash = StrokeStyle(lineWidth: 1, dash: [5, 4])

    var body: some View {
        Button(action: action) {
            Label { Text(title) } icon: { Image(icon: .plus) }
        }
        .buttonStyle(.belloTertiary)
        .padding(.vertical, isDashed ? Spacing.xs : 0)
        .overlay {
            if isDashed {
                RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                    .strokeBorder(Palette.roseDeepText, style: Self.dash)
                    .allowsHitTesting(false)
            }
        }
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    AddLinkButton(title: "formBuilder.addQuestion", identifier: "preview.add") {}
        .padding()
        .background(Palette.bg)
}
#endif
