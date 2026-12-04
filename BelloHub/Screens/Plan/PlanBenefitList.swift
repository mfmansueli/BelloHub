//
//  PlanBenefitList.swift
//  BelloHub
//

import SwiftUI

/// What Pro gives, one line each, with a small tile in the benefit's area color (D158, D178). The welcome adds a
/// quieter line under each (`showsDetails`). Each line reads as one element.
struct PlanBenefitList: View {
    let benefits: [PlanBenefit]
    var spacing = Spacing.row
    var showsDetails = false

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(benefits) { benefit in
                HStack(spacing: Spacing.row) {
                    IconTile(icon: benefit.icon, area: benefit.area, side: IconTile.compactSide)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(benefit.title)
                            .font(Typography.calloutStrong)
                            .foregroundStyle(Palette.ink)
                        if showsDetails {
                            Text(benefit.detail)
                                .font(Typography.footnote)
                                .foregroundStyle(Palette.ink2)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("plan.benefit.\(benefit.rawValue)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("plan.benefits")
    }
}

#Preview {
    VStack(spacing: Spacing.lg) {
        PlanBenefitList(benefits: PlanBenefit.ordered(for: .forms))
        PlanBenefitList(benefits: PlanBenefit.ordered(for: .plan), showsDetails: true)
    }
    .padding()
    .background(Palette.bg)
}
