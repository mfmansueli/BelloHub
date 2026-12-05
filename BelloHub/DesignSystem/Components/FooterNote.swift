//
//  FooterNote.swift
//  BelloHub
//

import SwiftUI

/// A quiet block of privacy or explanatory copy under a form or a list, with a small icon where the drawing has one.
struct FooterNote: View {
    private let text: Text
    private let icon: Icon?

    init(text: LocalizedStringKey, icon: Icon? = .lock) {
        self.init(Text(text), icon: icon)
    }

    /// A note whose words are not just a key: one that names something of hers, or a sentence built from a key.
    init(_ text: Text, icon: Icon? = .lock) {
        self.text = text
        self.icon = icon
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            // The icon takes the note's font, so it grows with the words of the one element it is part of.
            if let icon {
                Image(icon: icon)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink3)
                    .accessibilityHidden(true)
            }
            text
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}
