//
//  SettingsSection.swift
//  BelloHub
//

import SwiftUI

/// A titled block of a settings screen: the title as a heading, an optional line explaining it, then the content. The
/// booking and account screens are stacks of these over the background, as in the prototype, rather than grouped
/// lists, because their content is chips and choice cards that a list row cannot hold. The subtitle is secondary text
/// (COPY-1, DESIGN.md "Secondary text"): footnote in ink2, only when it adds what the title doesn't, and one line
/// (`SecondaryTextFitTests`). Promoted from Screens/BookingSettings because most settings screens use it.
struct SettingsSection<Content: View>: View {
    let title: LocalizedStringKey
    var subtitle: LocalizedStringKey?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(title)
                    .font(Typography.section)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle).font(Typography.footnote).foregroundStyle(Palette.ink2)
                }
            }
            content
        }
    }
}
