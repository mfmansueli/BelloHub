//
//  ProfileHeaderLabel.swift
//  BelloHub
//

import SwiftUI

/// The words of `ProfileHeader`: her name in serif, her profession and country, and the arrow; on the dark card of More
/// also "Open account". Measured on the mist (`MistContrastTests`) and on the card (`HeroContrastTests`).
struct ProfileHeaderLabel: View {
    let name: String
    let headline: String
    /// On the dark card (`HeroCard`).
    var isOnHero = false

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: name).font(Typography.subtitle).foregroundStyle(ink)
                if !headline.isEmpty {
                    Text(spoken: headline, locale: locale).font(Typography.meta).foregroundStyle(ink2)
                }
                if isOnHero {
                    Text("more.profileCard.open").font(Typography.metaStrong).foregroundStyle(ink2)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(icon: .forward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(ink2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var ink: Color { isOnHero ? HeroPalette.ink : Palette.ink }

    private var ink2: Color { isOnHero ? HeroPalette.ink2 : Palette.ink2 }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.lg) {
        ProfileHeaderLabel(name: "Maria Silva", headline: "Esthetician · Brazil")
        HeroCard { ProfileHeaderLabel(name: "Maria Silva", headline: "Esthetician · Brazil", isOnHero: true) }
    }
    .padding()
    .background { MistBackdrop() }
}
#endif
