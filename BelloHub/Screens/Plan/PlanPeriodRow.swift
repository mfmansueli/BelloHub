//
//  PlanPeriodRow.swift
//  BelloHub
//

import SwiftUI

/// One period of the plan as a row (D178): a round mark, the period's name with the saving's pill right after it (it
/// moves under the name when they do not fit side by side, and never covers the price), a quieter line under them, and
/// on the trailing side the billed price, the biggest price on the screen (Apple's rule), over "a year" or "a month".
/// The chosen row has a slowly turning gradient border with a soft glow (`rotatingGradientBorder`). At the
/// largest standard text size and above the price goes under the words, so the pill keeps its whole amount
/// ("Economize R$ 78,90" at xxxLarge on a 375 pt iPhone). Reads as one button, selected or not; every text in it is
/// read without the isolate marks the Arabic prices come wrapped in (`Text(spoken:locale:)`).
struct PlanPeriodRow: View {
    let title: String
    let saving: String?
    let detail: String?
    let price: String
    let perPeriod: String
    let isSelected: Bool
    var verticalPadding = Spacing.row
    let identifier: String
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            layout {
                HStack(spacing: Spacing.row) {
                    ChoiceMark(kind: .one, isOn: isSelected)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        titleLine
                        if let detail {
                            Text(spoken: detail, locale: locale).font(Typography.footnote).foregroundStyle(Palette.ink2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                priceBlock
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, verticalPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.surface, in: shape)
            .overlay { shape.strokeBorder(Palette.hairline, lineWidth: 1).opacity(isSelected ? 0 : 1) }
            .rotatingGradientBorder(in: shape, isActive: isSelected)
            .contentShape(shape)
        }
        .buttonStyle(ChoicePressStyle())
        .sensoryFeedback(.selection, trigger: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }

    // MARK: - Parts

    /// The price under the words from the largest standard size up.
    private var stacksPrice: Bool { dynamicTypeSize >= .xxxLarge }

    private var layout: AnyLayout {
        stacksPrice
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Spacing.row))
    }

    /// The name, and the saving's pill right after it while both fit on one line; under it otherwise. A flow and not a
    /// `ViewThatFits` of two stacks: the Dynamic Type audit reads text inside a `ViewThatFits` as text that does not
    /// scale, and the same two views now simply wrap.
    private var titleLine: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs) {
            name
            pill
        }
    }

    private var name: some View {
        Text(spoken: title, locale: locale).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var pill: some View {
        if let saving {
            // Whole at every size: no shrinking, which clipped "Economize € 29,89"; a pill wider than the row wraps.
            Text(spoken: saving, locale: locale)
                .font(Typography.caption)
                .foregroundStyle(Palette.roseDeepText)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Spacing.sm)
                .padding(.vertical, Spacing.xxs)
                .background(Palette.roseWash, in: Capsule())
        }
    }

    private var priceBlock: some View {
        VStack(alignment: stacksPrice ? .leading : .trailing, spacing: Spacing.xxs) {
            Text(spoken: price, locale: locale).font(Typography.emphasis).foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(PlanLayout.priceMinimumScale)
            Text(spoken: perPeriod, locale: locale).font(Typography.footnote).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .fixedSize(horizontal: !stacksPrice, vertical: false)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.sm) {
        PlanPeriodRow(
            title: "Annual", saving: "Save €29.89", detail: "€12.50 a month", price: "€149.99", perPeriod: "a year",
            isSelected: true, identifier: "yearly"
        ) {}
        PlanPeriodRow(
            title: "Monthly", saving: nil, detail: "No commitment", price: "€14.99", perPeriod: "a month",
            isSelected: false, identifier: "monthly"
        ) {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
