//
//  ProfileHeaderLabel.swift
//  BelloHub
//

import SwiftUI

/// The words of `ProfileHeader`: her photo (or initials), her name in serif, her profession and country, and the
/// arrow; on the dark card of More also "Open account", in Quick access "… · View account" on the same line (MR-M5).
/// Measured on the mist (`MistContrastTests`) and on the card (`HeroContrastTests`).
struct ProfileHeaderLabel: View {
    let name: String
    let headline: String
    /// Her profile's id, for her photo; nil draws no circle (previews, contrast tests).
    var ownerID: UUID?
    /// On the dark card (`HeroCard`).
    var isOnHero = false

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: Spacing.md) {
            if ownerID != nil {
                PhotoAvatar(name: name, ownerID: ownerID, size: 64)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: name).font(Typography.subtitle).foregroundStyle(ink)
                if isOnHero {
                    if !headline.isEmpty {
                        Text(spoken: headline, locale: locale).font(Typography.meta).foregroundStyle(ink2)
                    }
                    Text("more.profileCard.open").font(Typography.metaStrong).foregroundStyle(ink2)
                } else {
                    Text(spoken: quickAccessLine, locale: locale).font(Typography.meta).foregroundStyle(ink2)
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

    /// "Esthetician · Brazil · View account".
    private var quickAccessLine: String {
        let view = LocalizedStringResource("quickAccess.account.view", defaultValue: "View account")
            .resolved(in: locale)
        return (headline.isEmpty ? [view] : [headline, view]).joined(separator: SettingsStatusText.separator)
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
    .screenMist()
}
#endif
