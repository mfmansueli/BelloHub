//
//  PlanPeriodChoice.swift
//  BelloHub
//

import SwiftUI

/// Monthly and yearly side by side (`PlanPeriodTile`), the yearly one with its saving computed from the store's
/// prices, then one line saying both include everything. Two skeleton tiles while the store answers. At the
/// accessibility text sizes the tiles stack, so a price never squeezes.
struct PlanPeriodChoice: View {
    let offers: [PlanOffer]
    let isLoading: Bool
    let choice: PlanPeriod
    let savingsPercent: Int?
    /// A page that must fit on a small screen (`PlanLayout`): tighter tiles, and no "Both include everything" line
    /// on the smallest.
    var density = PlanLayout.Density.regular
    let onChoose: (PlanPeriod) -> Void

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// How far the saving's tab stands above the yearly tile (`PlanPeriodTile.badgeOverlap`).
    @ScaledMetric(relativeTo: .caption) private var badgeOverlap: CGFloat = 11

    private static let skeletonHeight: CGFloat = 88

    var body: some View {
        VStack(spacing: Spacing.sm) {
            if isLoading && offers.isEmpty {
                layout {
                    Skeleton(height: Self.skeletonHeight, cornerRadius: Radius.tile)
                    Skeleton(height: Self.skeletonHeight, cornerRadius: Radius.tile)
                }
                .accessibilityIdentifier("plan.loading")
            } else {
                layout {
                    ForEach(PlanPeriod.allCases) { period in
                        if let offer = offers.first(where: { $0.period == period }) { tile(offer) }
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                // Room for the saving's tab, which stands half above the yearly tile.
                .padding(.top, savingsPercent == nil ? 0 : Spacing.sm)
            }
            if PlanLayout.showsSameFeaturesLine(density) {
                Text("plan.sameFeatures")
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            // Stacked, the yearly tile's tab stands in the gap: the gap holds it, so it never covers the monthly tile's
            // check (SNAP-1 sheets, German at accessibility3).
            ? AnyLayout(VStackLayout(spacing: badgeOverlap + Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.row))
    }

    private func tile(_ offer: PlanOffer) -> some View {
        PlanPeriodTile(
            title: String(localized: offer.period.label.localized(in: locale)),
            price: offer.displayPrice,
            perPeriod: String(localized: offer.period.perPeriod.localized(in: locale)),
            saving: saving(for: offer.period),
            isSelected: choice == offer.period,
            verticalPadding: PlanLayout.tileVerticalPadding(density),
            priceFont: PlanLayout.priceFont(density),
            identifier: "plan.choice.\(offer.period.rawValue)"
        ) { onChoose(offer.period) }
    }

    private func saving(for period: PlanPeriod) -> String? {
        guard period == .yearly, let savingsPercent else { return nil }
        return String(localized: LocalizedStringResource("plan.saving", defaultValue: "Save \(savingsPercent)%")
            .localized(in: locale))
    }
}
