//
//  LiveResultLine.swift
//  BelloHub
//

import SwiftUI

/// The result she sees while she sets something (More canvas R9, D276), extracted from the price card's line: one line
/// under the control that changes as she types or picks ("The client sees: $60"), so she reads the result instead of a
/// rule (design language, "For someone new to apps"). The words come from the caller's pure rule; VoiceOver hears it
/// update. A full preview only where the page itself is the subject.
struct LiveResultLine: View {
    let text: Text
    let identifier: String

    var body: some View {
        text
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .accessibilityAddTraits(.updatesFrequently)
            .accessibilityIdentifier(identifier)
    }
}
