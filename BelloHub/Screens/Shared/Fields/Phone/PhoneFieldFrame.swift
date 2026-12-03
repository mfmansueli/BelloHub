//
//  PhoneFieldFrame.swift
//  BelloHub
//

import SwiftUI

/// What a phone field has around its box: the label above, a note and the problem under it.
struct PhoneFieldFrame<Content: View>: View {
    let title: LocalizedStringResource
    var note: LocalizedStringResource?
    let error: LocalizedStringResource?
    /// The number field's; the problem's text gets `<identifier>.error`.
    let identifier: String
    @ViewBuilder let content: Content

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // The field itself is named by it.
            Text(title.localized(in: locale))
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
            content
            if let note {
                Text(note.localized(in: locale))
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("\(identifier).note")
            }
            if let error {
                Text(error.localized(in: locale))
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("\(identifier).error")
            }
        }
    }
}
