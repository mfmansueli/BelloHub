//
//  PlanMemberSection.swift
//  BelloHub
//

import SwiftUI

/// More › Your plan while Pro runs (D178): her member card, what Pro gives (one line each), then Manage subscription
/// (Update payment while Apple retries a failed payment) and What Pro includes.
struct PlanMemberSection: View {
    let membership: PlanMembership
    let businessName: String?
    let benefits: [PlanBenefit]
    let onManage: () -> Void
    let onIncluded: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            PlanMemberCard(
                period: String(localized: membership.period.label.localized(in: locale)),
                businessName: businessName, detail: membership.detail(locale: locale)
            )
            PlanBenefitList(benefits: benefits)
            ListCard {
                Button(action: onManage) {
                    SettingsRow(icon: .gear, area: .rest, title: Text(manageTitle), showsChevron: true)
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("plan.manageButton")
                Button(action: onIncluded) {
                    SettingsRow(icon: .star, area: .rest, title: Text("plan.included.title"), showsChevron: true)
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("plan.includedButton")
            }
        }
    }

    private var manageTitle: LocalizedStringKey {
        membership.renewal == .paymentProblem ? "plan.updatePayment" : "plan.manage"
    }
}
