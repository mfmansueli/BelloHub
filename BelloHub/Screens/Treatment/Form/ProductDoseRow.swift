//
//  ProductDoseRow.swift
//  BelloHub
//

import SwiftUI

/// How much of a chosen product, under its name in the list (D163, R8): − and +, and the unit in a menu. It takes no
/// room until she wants it, because one row with the stepper is all it is.
struct ProductDoseRow: View {
    let dose: ProductDose
    let identifier: String
    let onChange: (ProductDose) -> Void

    @Environment(\.locale) private var locale

    private var unit: String { dose.unit ?? ProductUnit.milliliters.title.resolved(in: locale) }

    var body: some View {
        Stepper {
            Menu {
                ForEach(ProductUnit.allCases) { option in
                    Button { set(amount: dose.amount ?? 1, unit: option.title.resolved(in: locale)) } label: {
                        Text(option.title.localized(in: locale))
                    }
                }
            } label: {
                HStack(spacing: Spacing.xs) {
                    words.font(Typography.metaStrong).foregroundStyle(Palette.accent)
                    Image(icon: .chevronDown).iconFont(11, weight: .semibold).foregroundStyle(Palette.accent)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
            }
            .accessibilityIdentifier("\(identifier).unit")
        } onIncrement: {
            set(amount: dose.more, unit: unit)
        } onDecrement: {
            set(amount: dose.less, unit: unit)
        }
        .frame(minHeight: Spacing.gloveTarget)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }

    private var words: Text {
        guard let amount = dose.amount else { return Text("visitForm.product.amount") }
        return Text(verbatim: "\(ProductDose.amountText(amount, locale: locale)) \(unit)")
    }

    private func set(amount: Decimal?, unit: String) {
        let word = amount.map { ProductUnit.word(unit, beside: $0, locale: locale) }
        onChange(ProductDose(name: dose.name, amount: amount, unit: word))
    }
}
