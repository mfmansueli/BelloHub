//
//  ProductRow.swift
//  BelloHub
//

import SwiftUI

/// One product in the list: its name, brand and kind; tapping it opens the form. The Shared/Private chip is hidden in
/// v1 (D62-5): no client view shows products yet, so "Shared" would promise what nothing does.
struct ProductRow: View {
    let product: Product
    let onEdit: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: Spacing.row) {
                Image(icon: .box)
                    .foregroundStyle(Palette.neutralText)
                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                    .background(
                        Palette.neutralWash, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                    )
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: product.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text(spoken: details, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, Spacing.sm)
            .frame(minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("products.row.hint"))
        .accessibilityIdentifier("products.row.\(product.id.uuidString)")
    }

    /// "Acme · Serum", or just the kind when there is no brand.
    private var details: String {
        let category = String(localized: product.category.label.localized(in: locale))
        return ProductRules.details(brand: product.brand, category: category)
    }
}
