//
//  FieldDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// The confirmation before one of her own fields is deleted, shared by the swipe on the list and the delete button of
/// the field sheet. It says the field stops being asked and that what saved records hold stays, and it points to the
/// switch as the way to pause a field without deleting it.
private struct FieldDeletionDialog: ViewModifier {
    @Binding var field: RecordFieldSetting?
    let anchor: ConfirmationAnchor
    let name: (RecordFieldSetting) -> String
    let onSwitchOff: (RecordFieldSetting) -> Void
    let onConfirm: (RecordFieldSetting) -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.anchoredConfirmation(
            Text(LocalizedStringResource(
                "fieldEditor.delete.title", defaultValue: "Delete “\(field.map(name) ?? "")”?"
            ).localized(in: locale)),
            item: $field,
            anchor: anchor
        ) { field in
            Button(role: .destructive) { onConfirm(field) } label: { Text("fieldEditor.delete.confirm") }
                .accessibilityIdentifier("recordTemplate.deleteConfirmButton")
            if field.isOn {
                Button { onSwitchOff(field) } label: { Text("recordTemplate.switchOff") }
                    .accessibilityIdentifier("recordTemplate.deleteSwitchOffButton")
            }
            Button(role: .cancel) {} label: { Text("common.cancel") }
                .accessibilityIdentifier("deletionDialog.cancelButton")
        } message: { field in
            Text(field.place == .client ? "recordField.delete.client.message" : "fieldEditor.delete.message")
        }
    }
}

extension View {
    /// Asks before deleting `field` (set it to a field to present the dialog); calls `onConfirm` when she agrees and
    /// `onSwitchOff` when she takes the lighter way, which keeps the field and what was written (board 8O).
    /// `anchor`: as `deletionDialog`'s.
    func fieldDeletionDialog(
        _ field: Binding<RecordFieldSetting?>, anchor: ConfirmationAnchor = .control,
        name: @escaping (RecordFieldSetting) -> String, onSwitchOff: @escaping (RecordFieldSetting) -> Void,
        onConfirm: @escaping (RecordFieldSetting) -> Void
    ) -> some View {
        modifier(FieldDeletionDialog(
            field: field, anchor: anchor, name: name, onSwitchOff: onSwitchOff, onConfirm: onConfirm
        ))
    }
}
