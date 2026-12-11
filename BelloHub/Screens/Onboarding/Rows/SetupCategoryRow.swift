//
//  SetupCategoryRow.swift
//  BelloHub
//

import SwiftUI

/// The category of a service in the setup (canvas O3): one row with the chosen category that pushes the shared choice
/// list (`ChoiceListView`, D108), the same row and list as the service editor's: "New category" first, which asks for
/// the name in the same system alert, then "None" and the categories of her setup (`OnboardingServiceList.categories`).
/// One choice returns to the sheet, a category just named included. No Edit or Delete on the rows: nothing is saved
/// yet, and she arranges her categories later in Services.
///
/// Identifiers: `customService.categoryRow`; the list's `customService.category.list`, rows
/// `customService.category.<index>`, `.none`, `.newButton`, the alert's `.nameField` and `.addButton`.
struct SetupCategoryRow: View {
    @Binding var category: String
    /// Her setup's categories, plus any she named in this sheet.
    @Binding var categories: [String]

    @State private var showsNewCategory = false
    @Environment(\.locale) private var locale

    private let idPrefix = "customService.category"

    var body: some View {
        ChoiceLink(
            title: LocalizedStringResource("onb.service.category"),
            value: ServiceCategoryChoice.chosen(category, among: categories),
            placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
            identifier: "customService.categoryRow"
        ) {
            ChoiceListView(
                title: LocalizedStringResource("onb.service.category"),
                options: categories.map { ChoiceOption(id: $0, title: $0) },
                selection: .single(selection),
                idPrefix: idPrefix,
                noneTitle: LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale),
                addTitle: "services.category.name",
                onAdd: { showsNewCategory = true }
            )
            // On the list, not on the sheet under it, so the alert shows over what she is looking at.
            .newServiceCategoryAlert(isPresented: $showsNewCategory, idPrefix: idPrefix, onAdd: create)
        }
        .belloCard(cornerRadius: Radius.tile)
    }

    private var selection: Binding<String?> {
        Binding(
            get: { ServiceCategoryChoice.chosen(category, among: categories) },
            set: { category = $0 ?? "" }
        )
    }

    private func create(_ name: String) {
        guard let added = ServiceCategoryChoice.adding(name, to: categories) else { return }
        categories = added.categories
        category = added.chosen
    }
}
