//
//  FormNotice.swift
//  BelloHub
//

import SwiftUI

/// What happened, in one line or two, and the one thing that fixes it right under it.
struct FormNotice: View {
    let style: InlineNotice.Style
    let title: LocalizedStringKey
    var message: LocalizedStringKey?
    var icon: Icon?
    let actionTitle: LocalizedStringKey
    let actionIdentifier: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            InlineNotice(style: style, title: title, message: message, icon: icon)
            Button(action: action) { Text(actionTitle) }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier(actionIdentifier)
        }
        .accessibilityElement(children: .contain)
    }
}
