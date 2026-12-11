//
//  View+FieldError.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// A field's error, under the field and inside its card (More canvas R7, D275), extracted from the services
    /// editors: a footnote in coral that says what is wrong while she types, read by VoiceOver as it changes. Nothing
    /// while `message` is nil. `identifier` names the line for UI tests. `inset` lines it up with the field's words: a
    /// card's row edge by default, none in a row that pads itself.
    func fieldError(_ message: LocalizedStringKey?, identifier: String, inset: CGFloat = Spacing.md) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            self
            if let message {
                Text(message)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, inset)
                    .padding(.vertical, Spacing.sm)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier(identifier)
            }
        }
    }
}
