//
//  NewServiceCategoryAlert.swift
//  BelloHub
//

import SwiftUI

/// "New category": the system alert with one field, shared by the Services "+" menu, the Categories screen and the
/// service form's category list, so all three say the same words. `onAdd` gets the name she typed; the caller
/// decides what it becomes.
///
/// Identifiers: `<idPrefix>.nameField`, `<idPrefix>.addButton`.
private struct NewServiceCategoryAlert: ViewModifier {
    @Binding var isPresented: Bool
    let idPrefix: String
    let onAdd: (String) -> Void

    @State private var name = ""

    func body(content: Content) -> some View {
        content
            .alert(Text("services.category.name"), isPresented: $isPresented) {
                TextField(text: $name) { Text("onb.service.category") }
                    .accessibilityIdentifier("\(idPrefix).nameField")
                Button {
                    onAdd(name)
                    name = ""
                } label: { Text("optionAdd.add") }
                .disabled(OnboardingRules.cleaned(name).isEmpty)
                .accessibilityIdentifier("\(idPrefix).addButton")
                Button(role: .cancel) { name = "" } label: { Text("common.cancel") }
            }
    }
}

extension View {
    /// Asks for the name of a new category; `onAdd` gets what she typed.
    func newServiceCategoryAlert(
        isPresented: Binding<Bool>, idPrefix: String, onAdd: @escaping (String) -> Void
    ) -> some View {
        modifier(NewServiceCategoryAlert(isPresented: isPresented, idPrefix: idPrefix, onAdd: onAdd))
    }
}
