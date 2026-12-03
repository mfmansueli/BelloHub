//
//  FormDeleteItem.swift
//  BelloHub
//

import SwiftUI

/// The menu's Delete, for a form that was never sent.
struct FormDeleteItem: View {
    let action: () -> Void

    var body: some View {
        Button(role: .destructive, action: action) {
            Label { Text("removal.delete") } icon: { Image(icon: .trash) }
        }
        .accessibilityIdentifier("forms.action.delete")
    }
}
