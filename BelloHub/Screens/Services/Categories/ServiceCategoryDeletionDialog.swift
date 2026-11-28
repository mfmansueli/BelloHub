//
//  ServiceCategoryDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// "Delete “Facial”?" for one of her service categories (PICK-2): how many services will have no category, then the
/// destructive button. The one dialog of the Categories screen and the service form's category list, so a category
/// is deleted with the same words in both; the caller deletes through `ServicesViewModel.deleteCategory`. Its own
/// modifier rather than `deletionDialog`, because a category is a name, not an `Identifiable` item.
private struct ServiceCategoryDeletionDialog: ViewModifier {
    @Binding var category: String?
    let serviceCount: (String) -> Int
    let identifier: String
    let onConfirm: (String) -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.confirmationDialog(
            category.map(title) ?? Text(verbatim: ""),
            isPresented: Binding(get: { category != nil }, set: { if !$0 { category = nil } }),
            titleVisibility: .visible,
            presenting: category
        ) { category in
            Button(role: .destructive) { onConfirm(category) } label: { Text("services.category.delete.confirm") }
                .accessibilityIdentifier(identifier)
            Button(role: .cancel) {} label: { Text("common.cancel") }
        } message: { category in
            message(count: serviceCount(category))
        }
    }

    private func title(_ category: String) -> Text {
        Text(spoken: LocalizedStringResource(
            "services.category.delete.title", defaultValue: "Delete “\(category)”?"
        ), locale: locale)
    }

    private func message(count: Int) -> Text {
        guard count > 0 else { return Text("services.category.delete.unused") }
        return Text(spoken: LocalizedStringResource(
            "services.category.delete.inUse",
            defaultValue: "\(count) services will have no category. Nothing else about them changes."
        ), locale: locale)
    }
}

extension View {
    /// Asks before deleting `category` (set it to present the dialog); `serviceCount` says how many services are in
    /// it, `identifier` names the destructive button, `onConfirm` runs when she agrees.
    func serviceCategoryDeletionDialog(
        _ category: Binding<String?>, serviceCount: @escaping (String) -> Int, identifier: String,
        onConfirm: @escaping (String) -> Void
    ) -> some View {
        modifier(ServiceCategoryDeletionDialog(
            category: category, serviceCount: serviceCount, identifier: identifier, onConfirm: onConfirm
        ))
    }
}
