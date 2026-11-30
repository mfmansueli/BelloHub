//
//  PlanPeriodTile.swift
//  BelloHub
//

import SwiftUI

/// One period of the plan as a tile, beside the other (7.3, 2026-11-29): its name, the store's price and "a month" /
/// "a year". The chosen tile is raised on `surface` with a 2 pt outline in the action color and a filled check; the
/// other sits flat on `sunken` with an empty circle. The yearly tile carries its saving as a small tab on its top
/// edge. Reads as one button ("Yearly, R$ 399,90, a year, Save 17%"), selected or not.
struct PlanPeriodTile: View {
    let title: String
    let price: String
    let perPeriod: String
    let saving: String?
    let isSelected: Bool
    var verticalPadding = Spacing.row
    var priceFont = Typography.emphasis
    let identifier: String
    let action: () -> Void

    @Environment(\.motionPolicy) private var policy
    /// Half the saving tab's height, which stands inside the tile's top edge: the tile keeps that much room above its
    /// name at every text size.
    @ScaledMetric(relativeTo: .caption) private var badgeOverlap: CGFloat = 11

    private static let checkSide: CGFloat = 24

    var body: some View {
        Button(action: action) {
            // The price has the tile's whole width and one line: a number split in two ("₺3.499,|99" on an SE, SNAP-1)
            // reads as two numbers, so a long one shrinks a little instead (`PlanLayout.priceMinimumScale`). The check
            // sits at the end of the "a month" line without adding to the tile's height (the page fits an SE).
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: title).font(Typography.metaStrong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: price).font(priceFont).foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(PlanLayout.priceMinimumScale)
                Text(verbatim: perPeriod).font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.trailing, Self.checkSide + Spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .trailing) { check }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.md)
            // Both tiles keep the same room under the saving's tab, so their names line up beside each other and
            // the tab never covers a name.
            .padding(.top, badgeOverlap + Spacing.xs)
            .padding(.bottom, verticalPadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background { surface }
            .overlay { shape.strokeBorder(Palette.action, lineWidth: 2).opacity(isSelected ? 1 : 0) }
            .overlay(alignment: .topTrailing) { badge }
            .contentShape(shape)
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: isSelected)
        }
        .buttonStyle(ChoicePressStyle())
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }

    // MARK: - Parts

    /// Raised while chosen; flat otherwise. The elevation sits on the shape only, so the words cast no shadow.
    @ViewBuilder
    private var surface: some View {
        if isSelected {
            shape.fill(Palette.surface).belloElevation(.e1, cornerRadius: Radius.tile)
        } else {
            shape.fill(Palette.sunken)
        }
    }

    private var check: some View {
        ZStack {
            Circle().strokeBorder(Palette.fieldBorder, lineWidth: 1.5).opacity(isSelected ? 0 : 1)
            Image(icon: .check)
                .iconFont(12, weight: .bold)
                .foregroundStyle(Palette.onAction)
                .iconFrame(Self.checkSide)
                .background(Palette.action, in: Circle())
                .scaleEffect(isSelected || !policy.allowsMovement ? 1 : 0.6)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: Self.checkSide, height: Self.checkSide)
        .accessibilityHidden(true)
    }

    /// "Save 17%" as a tab centered on the tile's top edge, near its trailing corner.
    @ViewBuilder
    private var badge: some View {
        if let saving {
            Text(verbatim: saving)
                .font(Typography.caption)
                .foregroundStyle(Palette.onAction)
                .lineLimit(1)
                // "Économisez 17 %" at xxxLarge is wider than the tile's tab room: it shrinks, never "Économ…".
                .minimumScaleFactor(PlanLayout.badgeMinimumScale)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, Spacing.xxs)
                .background(Palette.action, in: Capsule())
                .padding(.trailing, Spacing.row)
                // Half of it stands above the edge. An alignment guide does not reach the overlay through the padding
                // (the tab sat inside the tile and covered the name), so it moves by its scaled half height.
                .offset(y: -badgeOverlap)
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
    }
}

#if DEBUG
#Preview {
    HStack(spacing: Spacing.row) {
        PlanPeriodTile(
            title: "Monthly", price: "R$ 39,90", perPeriod: "a month", saving: nil, isSelected: false,
            identifier: "monthly"
        ) {}
        PlanPeriodTile(
            title: "Yearly", price: "R$ 399,90", perPeriod: "a year", saving: "Save 17%", isSelected: true,
            identifier: "yearly"
        ) {}
    }
    .fixedSize(horizontal: false, vertical: true)
    .padding()
    .padding(.top, Spacing.md)
    .background(Palette.bg)
}
#endif
