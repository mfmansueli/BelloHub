//
//  ServiceCategoryRenameAlert.swift
//  BelloHub
//

import SwiftUI

/// "Rename category" (PICK-2): the system alert with the category's name in a field, shared by the Categories
/// screen and the service form's category list, so both say the same words. `onRename` gets the category and the
/// name she typed; `ServicesViewModel.renameCategory` decides what it becomes and rewrites every service in it.
///
/// Identifiers: `<idPrefix>.renameField`, `<idPrefix>.renameButton`.
private struct ServiceCategoryRenameAlert: ViewModifier {
    /// The category she asked to rename; the alert takes it and sets it back to nil, so she can ask again.
    @Binding var category: String?
    let idPrefix: String
    let onRename: (String, String) -> Void

    @State private var target: String?
    @State private var name = ""
    @State private var isShown = false

    func body(content: Content) -> some View {
        content
            // The field starts with the name she has, set before the alert shows so it never opens empty.
            .onChange(of: category) { _, asked in
                guard let asked else { return }
                target = asked
                name = asked
                category = nil
                isShown = true
            }
            .alert(Text("services.category.rename.title"), isPresented: $isShown) {
                TextField(text: $name) { Text("onb.service.category") }
                    .accessibilityIdentifier("\(idPrefix).renameField")
                Button { if let target { onRename(target, name) } } label: {
                    Text("services.category.rename.action")
                }
                .disabled(OnboardingRules.cleaned(name).isEmpty)
                .accessibilityIdentifier("\(idPrefix).renameButton")
                Button(role: .cancel) {} label: { Text("common.cancel") }
            } message: {
                Text("services.category.rename.message")
            }
    }
}

extension View {
    /// Asks for a new name of `category` (set it to present the alert); `onRename` gets the category and the name.
    func serviceCategoryRenameAlert(
        _ category: Binding<String?>, idPrefix: String, onRename: @escaping (String, String) -> Void
    ) -> some View {
        modifier(ServiceCategoryRenameAlert(category: category, idPrefix: idPrefix, onRename: onRename))
    }
}
