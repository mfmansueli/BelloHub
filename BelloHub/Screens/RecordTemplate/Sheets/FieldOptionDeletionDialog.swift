//
//  FieldOptionDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// The confirmation before one answer or choice of a record field is deleted from the visit form's list (owner,
/// 2026-11-28): a quick answer of a written field, or a choice of one of her own fields. It names the option and says
/// that saved records keep what they say; only the next visits stop offering it. Suggested answers
/// (`FieldAnswersSheet`) and the field's sheet do not ask, because nothing there is kept until she taps Save.
private struct FieldOptionDeletionDialog<Item: Identifiable>: ViewModifier {
    @Binding var item: Item?
    let anchor: ConfirmationAnchor
    let name: (Item) -> String
    let onConfirm: (Item) -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.deletionDialog(
            $item,
            anchor: anchor,
            title: { item in
                Text(spoken: LocalizedStringResource(
                    "recordTemplate.option.delete.title", defaultValue: "Delete “\(name(item))”?"
                ), locale: locale)
            },
            message: { _ in
                Text(LocalizedStringResource(
                    "recordTemplate.option.delete.message",
                    defaultValue: "It won't show in new visits; saved records keep it."
                ))
            },
            confirm: DeletionConfirm(
                title: "recordTemplate.option.delete.confirm", identifier: "recordTemplate.optionDeleteConfirmButton"
            ),
            onConfirm: onConfirm
        )
    }
}

extension View {
    /// Asks before deleting one answer or choice of a field (set `item` to present the dialog); calls `onConfirm` when
    /// she agrees. `anchor`: as `deletionDialog`'s.
    func fieldOptionDeletionDialog<Item: Identifiable>(
        _ item: Binding<Item?>, anchor: ConfirmationAnchor = .control, name: @escaping (Item) -> String,
        onConfirm: @escaping (Item) -> Void
    ) -> some View {
        modifier(FieldOptionDeletionDialog(item: item, anchor: anchor, name: name, onConfirm: onConfirm))
    }
}
