//
//  ServiceCategorySection.swift
//  BelloHub
//

import SwiftUI

/// The category of the service (D108), a row of the card under the price (E1) that pushes the list of the ones she
/// uses (`ServiceCategoryList`), "New category" first. With one category the list has no title to carry a "···" menu
/// (D181), so renaming and deleting live in that list (C5). The category is optional, so the list starts with "None". A new
/// name joins her categories at once and comes back chosen; it is kept with the service when she saves, which is
/// where her categories live (`ServiceRules.categories`), so every later form lists it. Renaming or deleting one
/// there rewrites her services through the ViewModel first (PICK-2); the list and this form follow once it is stored.
struct ServiceCategorySection: View {
    @Binding var draft: ServiceDraft
    /// The categories she uses, plus any she named in this form.
    @Binding var categories: [String]
    let viewModel: ServicesViewModel

    var body: some View {
        ChoiceLink(
            title: LocalizedStringResource("onb.service.category"),
            value: ServiceCategoryChoice.chosen(draft.category, among: categories),
            placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
            identifier: "serviceEditor.categoryRow"
        ) {
            ServiceCategoryList(
                categories: categories, selection: selection, onCreate: create,
                serviceCount: viewModel.serviceCount(in:), onRename: rename, onDelete: delete
            )
        }
    }

    private var selection: Binding<String?> {
        Binding(
            get: { ServiceCategoryChoice.chosen(draft.category, among: categories) },
            set: { draft.category = $0 ?? "" }
        )
    }

    private func create(_ name: String) {
        guard let added = ServiceCategoryChoice.adding(name, to: categories) else { return }
        categories = added.categories
        draft.category = added.chosen
    }

    private func rename(_ category: String, to raw: String) {
        Task {
            guard let name = await viewModel.renameCategory(category, to: raw, among: categories) else { return }
            categories = ServiceCategoryChoice.renaming(category, to: name, in: categories)
            draft.category = ServiceCategoryChoice.current(draft.category, after: category, becomes: name)
        }
    }

    private func delete(_ category: String) {
        Task {
            guard await viewModel.deleteCategory(category) else { return }
            categories = ServiceCategoryChoice.removing(category, from: categories)
            draft.category = ServiceCategoryChoice.current(draft.category, after: category, becomes: "")
        }
    }
}
