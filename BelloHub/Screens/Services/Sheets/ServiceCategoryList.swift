//
//  ServiceCategoryList.swift
//  BelloHub
//

import SwiftUI

/// The list "Category" pushes from the service form (D108): "New category" first, which asks for the name in the
/// system alert, then "None" and her categories. One choice returns to the form, the category just named included.
/// The alert sits on this screen, not on the form under it, so it shows over the list she is looking at.
///
/// Identifiers: `serviceEditor.category.list`, rows `serviceEditor.category.<index>`, `.none`, `.newButton`, the
/// alert's `.nameField` and `.addButton`.
struct ServiceCategoryList: View {
    let categories: [String]
    let selection: Binding<String?>
    let onCreate: (String) -> Void

    @State private var showsNewCategory = false
    @State private var newName = ""
    @Environment(\.locale) private var locale

    private let idPrefix = "serviceEditor.category"

    var body: some View {
        ChoiceListView(
            title: LocalizedStringResource("onb.service.category"),
            options: categories.map { ChoiceOption(id: $0, title: $0) },
            selection: .single(selection),
            idPrefix: idPrefix,
            noneTitle: LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale),
            addTitle: "services.category.name",
            onAdd: { showsNewCategory = true },
            emptyIcon: .sparkle
        )
        .alert(Text("services.category.name"), isPresented: $showsNewCategory) {
            TextField(text: $newName) { Text("onb.service.category") }
                .accessibilityIdentifier("\(idPrefix).nameField")
            Button { commit() } label: { Text("optionAdd.add") }
                .accessibilityIdentifier("\(idPrefix).addButton")
            Button(role: .cancel) { newName = "" } label: { Text("common.cancel") }
        }
    }

    private func commit() {
        onCreate(newName)
        newName = ""
    }
}
