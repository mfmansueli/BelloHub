//
//  ServiceCategorySection.swift
//  BelloHub
//

import SwiftUI

/// The category of the service (D108): one row with the chosen category that pushes the list of the ones she uses
/// (`ServiceCategoryList`), "New category" first. The category is optional, so the list starts with "None". A new
/// name joins her categories at once and comes back chosen; it is kept with the service when she saves, which is
/// where her categories live (`ServiceRules.categories`), so every later form lists it.
struct ServiceCategorySection: View {
    @Binding var draft: ServiceDraft
    /// The categories she uses, plus any she named in this form.
    @Binding var categories: [String]

    var body: some View {
        ChoiceLink(
            title: LocalizedStringResource("onb.service.category"),
            value: ServiceCategoryChoice.chosen(draft.category, among: categories),
            placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
            identifier: "serviceEditor.categoryRow"
        ) {
            ServiceCategoryList(categories: categories, selection: selection, onCreate: create)
        }
        .belloCard(cornerRadius: Radius.tile)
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
}
