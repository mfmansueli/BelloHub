//
//  FormActionItems.swift
//  BelloHub
//

import SwiftUI

/// The items of a saved form's menu.
struct FormActionItems: View {
    let actions: FormActions

    var body: some View {
        if let test = actions.test {
            item("forms.action.test", icon: .play, identifier: "forms.action.test", action: test)
        }
        item("forms.action.edit", icon: .pencil, identifier: "forms.action.edit", action: actions.edit)
        item("forms.action.duplicate", icon: .copy, identifier: "forms.action.duplicate", action: actions.duplicate)
        Divider()
        item("forms.action.archive", icon: .archive, identifier: "forms.action.archive", action: actions.archive)
        if let delete = actions.delete { FormDeleteItem(action: delete) }
    }

    private func item(
        _ title: LocalizedStringKey, icon: Icon, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) { Label { Text(title) } icon: { Image(icon: icon) } }
            .accessibilityIdentifier(identifier)
    }
}
