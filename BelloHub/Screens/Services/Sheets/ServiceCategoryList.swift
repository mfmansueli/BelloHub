//
//  ServiceCategoryList.swift
//  BelloHub
//

import SwiftUI

/// The list "Category" pushes from the service form (D108): "New category" first, which asks for the name in the
/// system alert, then "None" and her categories. One choice returns to the form, the category just named included.
/// Her categories offer Edit (the rename alert) and Delete (the dialog that says how many services will have no
/// category) by swipe and long press, the same alert and dialog as the Categories screen (PICK-2). The alerts sit on
/// this screen, not on the form under it, so they show over the list she is looking at.
///
/// Identifiers: `serviceEditor.category.list`, rows `serviceEditor.category.<index>` with `.deleteAction` and
/// `.editAction`, `.none`, `.newButton`, the new-category alert's `.nameField` and `.addButton`, the rename alert's
/// `.renameField` and `.renameButton`, the delete dialog's `.deleteConfirmButton`.
struct ServiceCategoryList: View {
    let categories: [String]
    let selection: Binding<String?>
    let onCreate: (String) -> Void
    /// How many of her services are in a category, for the delete dialog.
    let serviceCount: (String) -> Int
    /// The category and the name she typed for it.
    let onRename: (String, String) -> Void
    let onDelete: (String) -> Void

    @State private var showsNewCategory = false
    @State private var newName = ""
    @State private var renaming: String?
    @State private var pendingDeletion: String?
    @Environment(\.locale) private var locale

    private let idPrefix = "serviceEditor.category"

    var body: some View {
        ChoiceListView(
            title: LocalizedStringResource("onb.service.category"),
            options: categories.map { ChoiceOption(id: $0, title: $0, isEditable: true) },
            selection: .single(selection),
            idPrefix: idPrefix,
            noneTitle: LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale),
            addTitle: "services.category.name",
            onAdd: { showsNewCategory = true },
            emptyIcon: .sparkle,
            onEdit: { renaming = $0 },
            onDelete: { pendingDeletion = $0 }
        )
        .alert(Text("services.category.name"), isPresented: $showsNewCategory) {
            TextField(text: $newName) { Text("onb.service.category") }
                .accessibilityIdentifier("\(idPrefix).nameField")
            Button { commit() } label: { Text("optionAdd.add") }
                .accessibilityIdentifier("\(idPrefix).addButton")
            Button(role: .cancel) { newName = "" } label: { Text("common.cancel") }
        }
        .serviceCategoryRenameAlert($renaming, idPrefix: idPrefix, onRename: onRename)
        .serviceCategoryDeletionDialog(
            $pendingDeletion, anchor: .row, serviceCount: serviceCount, identifier: "\(idPrefix).deleteConfirmButton",
            onConfirm: onDelete
        )
    }

    private func commit() {
        onCreate(newName)
        newName = ""
    }
}
