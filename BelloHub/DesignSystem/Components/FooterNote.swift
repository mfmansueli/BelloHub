//
//  FooterNote.swift
//  BelloHub
//

import SwiftUI

/// A quiet block of privacy or explanatory copy under a form or a list.
struct FooterNote: View {
    let text: LocalizedStringKey
    var icon: Icon = .lock

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
            // The icon takes the note's font so it grows with the words at every size (F2-11; an icon capped at AX3
            // made the combined note read as "partially" following Dynamic Type).
            Image(icon: icon)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink3)
                .accessibilityHidden(true)
            Text(text)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}
