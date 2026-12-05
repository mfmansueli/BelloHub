//
//  FormRememberFieldLabel.swift
//  BelloHub
//

import SwiftUI

/// One of her fields in "Always remember": its name, what it holds, and, dimmed, why it does not take this answer.
struct FormRememberFieldLabel: View {
    let row: ClientFieldRows.Row
    let fit: FormFieldFit?
    let isOn: Bool
    @Environment(\.locale) private var locale

    var body: some View {
        ListRowContent(
            title: Text(verbatim: row.name), titleColor: fit?.value == nil ? Palette.ink2 : Palette.ink,
            accessories: fit?.value == nil ? [] : [.mark(isOn: isOn)]
        ) {
            EmptyView()
        } details: {
            Text((row.setting?.kind ?? row.entry?.kind ?? .text).title)
            if let reason = fit?.reason(locale: locale) {
                Text(verbatim: reason).foregroundStyle(Palette.amberText)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(minHeight: Spacing.gloveTarget)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
