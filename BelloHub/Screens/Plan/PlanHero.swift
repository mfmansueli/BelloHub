//
//  PlanHero.swift
//  BelloHub
//

import SwiftUI

/// Plan's hero (D178): the Bello Hub icon floating on a soft aurora of the brand's colors with a few twinkling stars,
/// "Bello Hub PRO" with its metal "PRO", and the door's one line under it (`PlanStatusLine`). No ring or halo behind
/// the icon (owner, canvas v4). The aurora fades out toward the bottom, so the page has no hard edge. Every effect is
/// still with Reduce Motion. Read as one element, identified `plan.status`.
struct PlanHero: View {
    let line: PlanStatusLine?
    /// A short page: a smaller icon and hero (`PlanLayout`).
    let density: PlanLayout.Density
    /// What she calls the people she serves, for the held line (`HeldClientsTexts`).
    var term = ClientTerm.client

    @Environment(\.locale) private var locale

    /// How far the aurora reaches above the hero, under the bar, so it has no top edge either.
    private static let auroraOverhang: CGFloat = 60

    var body: some View {
        VStack(spacing: Spacing.sm) {
            FloatingBrandMark(size: PlanLayout.iconSize(density))
            VStack(spacing: Spacing.xs) {
                ProWordmark()
                if let line {
                    Text(spoken: line.text(locale: locale, term: term), locale: locale)
                        .font(Typography.meta)
                        // The primary ink: on the aurora's brightest point in dark mode the quieter ink2 falls under
                        // 4.5:1 (`ProContrastTests`).
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: PlanLayout.heroHeight(density))
        .background {
            AuroraBackdrop()
                .padding(.horizontal, -Spacing.gutter)
                .padding(.top, -Self.auroraOverhang)
        }
        .background { TwinklingSparkles() }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("plan.status")
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        PlanHero(line: .forms, density: .regular)
        PlanHero(line: .limitReached(limit: 10), density: .tight)
    }
    .padding()
    .background(Palette.bg)
}
#endif
