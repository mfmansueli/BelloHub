//
//  PlanPeriodChoice.swift
//  BelloHub
//

import SwiftUI

/// Annual and Monthly, one row each (D178): Annual first, with the saving in a small pill right after its name and a
/// month of it on the line under; Monthly with "No commitment". The billed price is each row's biggest number. Two
/// skeleton rows while the store answers.
struct PlanPeriodChoice: View {
    let offers: [PlanOffer]
    let isLoading: Bool
    let choice: PlanPeriod
    /// "€29.89", the yearly saving, or nil when there is none.
    let savingsText: String?
    /// "€12.50", a month of the yearly plan.
    let yearlyPerMonthText: String?
    /// A page that must fit on a small screen (`PlanLayout`): tighter rows.
    var density = PlanLayout.Density.regular
    let onChoose: (PlanPeriod) -> Void

    @Environment(\.locale) private var locale

    /// Annual first, as drawn.
    private static let order: [PlanPeriod] = [.yearly, .monthly]
    private static let skeletonHeight: CGFloat = 64

    var body: some View {
        VStack(spacing: Spacing.sm) {
            if isLoading && offers.isEmpty {
                Skeleton(height: Self.skeletonHeight, cornerRadius: Radius.tile)
                Skeleton(height: Self.skeletonHeight, cornerRadius: Radius.tile)
                    .accessibilityIdentifier("plan.loading")
            } else {
                ForEach(Self.order) { period in
                    if let offer = offers.first(where: { $0.period == period }) { row(offer) }
                }
            }
        }
    }

    private func row(_ offer: PlanOffer) -> some View {
        PlanPeriodRow(
            title: String(localized: offer.period.label.localized(in: locale)),
            saving: saving(for: offer.period),
            detail: detail(for: offer.period),
            price: offer.displayPrice,
            perPeriod: String(localized: offer.period.perPeriod.localized(in: locale)),
            isSelected: choice == offer.period,
            verticalPadding: PlanLayout.rowVerticalPadding(density),
            identifier: "plan.choice.\(offer.period.rawValue)"
        ) { onChoose(offer.period) }
    }

    private func saving(for period: PlanPeriod) -> String? {
        guard period == .yearly, let savingsText else { return nil }
        return String(localized: LocalizedStringResource("plan.save", defaultValue: "Save \(savingsText)")
            .localized(in: locale))
    }

    private func detail(for period: PlanPeriod) -> String? {
        switch period {
        case .yearly:
            yearlyPerMonthText.map { month in
                String(localized: LocalizedStringResource("plan.yearly.perMonth", defaultValue: "\(month) a month")
                    .localized(in: locale))
            }
        case .monthly:
            String(localized: LocalizedStringResource("plan.monthly.detail").localized(in: locale))
        }
    }
}
