//
//  PlanHero.swift
//  BelloHub
//

import SwiftUI

/// Plan's hero (7.3): "Bello Hub Pro", her status, one line under it and, without a plan, the ring of free
/// registrations left (`PlanAllowance`, `CountRing`). The card's living surface (the wandering orange mist) is its
/// effect, and the ring draws in when the screen appears; it does not shine, since the purchase button is the screen's
/// one shining element. Read as one element, identified `plan.status`.
struct PlanHero: View {
    let state: SubscriptionState
    let allowance: PlanAllowance?
    /// A small iPhone: no "Bello Hub Pro" line, a smaller title and a tighter inset (`PlanLayout`).
    let density: PlanLayout.Density
    /// What she calls the people she serves, for the held caption (`HeldClientsTexts`).
    var term = ClientTerm.client

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let padding = PlanLayout.heroPadding(density, accessibilitySize: isLarge)
        HeroCard(isAnimated: true, showsSheen: false, padding: padding) {
            layout {
                texts.frame(maxWidth: .infinity, alignment: .leading)
                if let allowance {
                    CountRing(count: allowance.remaining, total: allowance.limit, caption: Text("plan.ring.free"))
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("plan.status")
    }

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    /// The ring sits beside the words; from xxxLarge it goes under them, so the words keep the width (beside it French
    /// "d'abonnement" broke inside the word at xxxLarge on an SE; SNAP-1).
    private var layout: AnyLayout {
        dynamicTypeSize >= .xxxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.md))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Spacing.md))
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if PlanLayout.showsEyebrow(density, state: state) {
                HStack(spacing: Spacing.xs) {
                    Image(icon: .star).accessibilityHidden(true)
                    Text(verbatim: PlanProducts.groupName).font(Typography.metaStrong)
                }
                .foregroundStyle(HeroPalette.ink2)
            }
            Text(title).font(PlanLayout.titleFont(density, accessibilitySize: isLarge)).foregroundStyle(HeroPalette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let allowance {
                Text(spoken: allowance.captionText(locale: locale, term: term), locale: locale)
                    .font(Typography.metaStrong).foregroundStyle(HeroPalette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("plan.registrations")
            } else {
                Text(spoken: subtitle, locale: locale).font(Typography.meta).foregroundStyle(HeroPalette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Texts

    private var title: LocalizedStringKey {
        switch state {
        case .unknown: "plan.status.checking"
        case .none: "plan.status.none"
        case .active: "plan.status.active"
        case .inGracePeriod: "plan.status.grace"
        case .paymentIssue: "plan.status.paymentIssue"
        case .revoked: "plan.status.revoked"
        }
    }

    private var subtitle: String {
        switch state {
        case .unknown: return String(interface: LocalizedStringResource("plan.status.checking.subtitle"))
        case .none: return String(interface: LocalizedStringResource("plan.status.none.subtitle"))
        case .active(let period, let expiresAt, let willRenew):
            let formatters = Formatters(locale: locale, timeZone: .current, currencyCode: "EUR")
            let periodName = String(localized: period.label.localized(in: locale))
            guard let expiresAt else { return periodName }
            let day = formatters.shortDate(expiresAt)
            return willRenew
                ? String(localized: LocalizedStringResource(
                    "plan.status.renews", defaultValue: "\(periodName) · renews on \(day)"
                ).localized(in: locale))
                : String(localized: LocalizedStringResource(
                    "plan.status.endsOn", defaultValue: "\(periodName) · ends on \(day)"
                ).localized(in: locale))
        case .inGracePeriod: return String(interface: LocalizedStringResource("plan.status.grace.subtitle"))
        case .paymentIssue: return String(interface: LocalizedStringResource("plan.status.paymentIssue.subtitle"))
        case .revoked: return String(interface: LocalizedStringResource("plan.status.revoked.subtitle"))
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        PlanHero(
            state: .none,
            allowance: PlanAllowance(
                usage: RegistrationUsage(quota: RegistrationQuota(ledgerCount: 4, hasActivePlan: false)),
                state: .none, mode: .plan
            ),
            density: .regular
        )
        PlanHero(state: .active(period: .yearly, expiresAt: nil, willRenew: true), allowance: nil, density: .regular)
    }
    .padding()
    .background(Palette.bg)
}
#endif
