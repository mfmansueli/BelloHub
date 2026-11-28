//
//  AddOnDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// "Delete “LED light”?" for one of her add-ons, with what stays. The one dialog of the Add-ons list, the add-on form
/// and every pushed add-on list (PICK-2), so an add-on is deleted with the same words wherever she is; the caller
/// deletes through `AddOnsViewModel.delete`.
private struct AddOnDeletionDialog: ViewModifier {
    @Binding var addOn: AddOn?
    let anchor: ConfirmationAnchor
    let identifier: String
    let onConfirm: (AddOn) -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.deletionDialog(
            $addOn,
            anchor: anchor,
            title: { addOn in
                Text(spoken: LocalizedStringResource(
                    "addOns.delete.title", defaultValue: "Delete “\(addOn.name)”?"
                ), locale: locale)
            },
            message: { _ in Text("addOns.delete.message") },
            confirm: DeletionConfirm(title: "addOns.delete.confirm", identifier: identifier),
            onConfirm: onConfirm
        )
    }
}

extension View {
    /// Asks before deleting `addOn` (set it to present the dialog); `identifier` names the destructive button,
    /// `onConfirm` runs when she agrees. `anchor`: as `deletionDialog`'s.
    func addOnDeletionDialog(
        _ addOn: Binding<AddOn?>, anchor: ConfirmationAnchor = .control, identifier: String,
        onConfirm: @escaping (AddOn) -> Void
    ) -> some View {
        modifier(AddOnDeletionDialog(addOn: addOn, anchor: anchor, identifier: identifier, onConfirm: onConfirm))
    }
}
