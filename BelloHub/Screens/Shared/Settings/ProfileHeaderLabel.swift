//
//  ProfileHeaderLabel.swift
//  BelloHub
//

import SwiftUI

/// The words of `ProfileHeader`: her name in serif, her profession and country, and the arrow. Measured on the mist
/// (`MistContrastTests`).
struct ProfileHeaderLabel: View {
    let name: String
    let headline: String

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: name).font(Typography.subtitle).foregroundStyle(Palette.ink)
                if !headline.isEmpty {
                    Text(spoken: headline, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(icon: .forward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
    }
}

#if DEBUG
#Preview {
    ProfileHeaderLabel(name: "Maria Silva", headline: "Esthetician · Brazil")
        .padding()
        .background { MistBackdrop() }
}
#endif
