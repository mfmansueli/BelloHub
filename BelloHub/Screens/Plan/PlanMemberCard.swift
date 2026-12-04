//
//  PlanMemberCard.swift
//  BelloHub
//

import SwiftUI

/// Her member card on More › Your plan with Pro (D178): a dark card in every appearance, like a real one, with a slow
/// holographic sheen behind its words. The brand icon, "BELLO HUB PRO", the plan's pill (Annual or Monthly), her
/// business's name, and "Member since … · Renews on …" (`PlanMembership`). Read as one element, identified
/// `plan.status`, which starts with "Bello Hub Pro".
struct PlanMemberCard: View {
    let period: String
    let businessName: String?
    let detail: String?

    @Environment(\.locale) private var locale

    private static let iconSize: CGFloat = 38
    private static let minimumHeight: CGFloat = 150
    /// The space between the letters of "BELLO HUB PRO", in ems.
    private static let tracking: CGFloat = 0.12

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.row) {
                FloatingBrandMark(size: Self.iconSize, floats: false)
                wordmark.frame(maxWidth: .infinity, alignment: .leading)
                Text(verbatim: period)
                    .font(Typography.footnoteStrong)
                    .foregroundStyle(ProPalette.cardInk)
                    .lineLimit(1)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xxs)
                    .background(ProPalette.cardPill, in: Capsule())
            }
            .padding(.bottom, Spacing.md)
            if let businessName, !businessName.isEmpty {
                Text(verbatim: businessName)
                    .font(Typography.barName)
                    .foregroundStyle(ProPalette.cardInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let detail {
                Text(spoken: detail, locale: locale)
                    .font(Typography.footnote)
                    .foregroundStyle(ProPalette.cardInk2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Self.minimumHeight, alignment: .topLeading)
        .background {
            shape
                .fill(LinearGradient(
                    colors: [ProPalette.cardStart, ProPalette.cardEnd], startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .holographicSheen(in: shape)
        }
        .overlay { shape.strokeBorder(ProPalette.cardEdge, lineWidth: 1) }
        .belloElevation(.e1, cornerRadius: Radius.card)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("plan.status")
    }

    /// "BELLO HUB PRO", read "Bello Hub Pro".
    private var wordmark: some View {
        HStack(spacing: Spacing.xs) {
            Text(verbatim: "BELLO HUB").foregroundStyle(ProPalette.cardInk)
            Text(verbatim: "PRO").foregroundStyle(ProPalette.cardAccent)
        }
        .font(Typography.footnoteStrong)
        .tracking(Typography.footnoteStrong.size * Self.tracking)
        .lineLimit(1)
        .minimumScaleFactor(PlanLayout.badgeMinimumScale)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: PlanProducts.groupName))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
    }
}

#if DEBUG
#Preview {
    PlanMemberCard(
        period: "Annual", businessName: "Studio Marina Silva",
        detail: "Member since December 2026 · Renews on Dec 4, 2027"
    )
    .padding()
    .background(Palette.bg)
}
#endif
