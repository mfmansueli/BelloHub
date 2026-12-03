//
//  AddLinkButton.swift
//  BelloHub
//

import SwiftUI

/// "+ Add question" under the card it adds to: a text button of its own, centered, as the approved drawings have it
/// (1H, 1I, 1K, 7E). An add row inside a list is `AddRowLabel`.
struct AddLinkButton: View {
    let title: LocalizedStringKey
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label { Text(title) } icon: { Image(icon: .plus) }
        }
        .buttonStyle(.belloTertiary)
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
