//
//  ProductDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// The confirmation before a product is deleted from her list, shared by the swipe on Products, the product's sheet and
/// the visit form's "Products used" list (owner, 2026-11-28: one rule per item). It names the product and says that the
/// records which mention it keep their own words.
private struct ProductDeletionDialog: ViewModifier {
    @Binding var product: Product?
    let anchor: ConfirmationAnchor
    let identifier: String
    let onConfirm: (Product) -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.deletionDialog(
            $product,
            anchor: anchor,
            title: { product in
                Text(spoken: LocalizedStringResource(
                    "products.delete.title", defaultValue: "Delete “\(product.name)”?"
                ), locale: locale)
            },
            message: { _ in Text("products.delete.message") },
            confirm: DeletionConfirm(title: "products.delete.confirm", identifier: identifier),
            onConfirm: onConfirm
        )
    }
}

extension View {
    /// Asks before deleting `product` (set it to a product to present the dialog); calls `onConfirm` when she agrees.
    /// `identifier` is the confirm button's: `products.deleteConfirmButton` on the lists,
    /// `productEditor.deleteConfirmButton` in the sheet. `anchor`: as `deletionDialog`'s.
    func productDeletionDialog(
        _ product: Binding<Product?>, anchor: ConfirmationAnchor = .control,
        identifier: String = "products.deleteConfirmButton", onConfirm: @escaping (Product) -> Void
    ) -> some View {
        modifier(ProductDeletionDialog(product: product, anchor: anchor, identifier: identifier, onConfirm: onConfirm))
    }
}
