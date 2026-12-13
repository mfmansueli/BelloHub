//
//  AddMenu.swift
//  BelloHub
//

import SwiftUI

/// The one Add of a list (More canvas R4, D272), extracted from Services' Add (D262): the word "Add" in the top corner;
/// a native menu when more than one thing can be added, a plain button when only one can. Reorder is not here: it
/// lives in the rows' long-press menu. Put it in a `ToolbarItem(placement: .topBarTrailing)`.
struct AddMenu<Items: View>: View {
    let identifier: String
    /// True outside a toolbar (a section title): the word alone answered in 30 x 20 pt there (W8 audit), so the label
    /// itself takes the 44 pt target. A toolbar sizes its items already.
    var fillsTarget = false
    @ViewBuilder let items: Items

    var body: some View {
        Menu { items } label: {
            if fillsTarget {
                Text("common.add")
                    .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                    .contentShape(Rectangle())
            } else {
                Text("common.add")
            }
        }
        .accessibilityIdentifier(identifier)
    }
}

extension AddMenu where Items == EmptyView {
    /// Only one thing can be added: the same word, as a button.
    static func single(identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text("common.add") }
            .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        Palette.bg
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    AddMenu.single(identifier: "preview.addOne") {}
                }
                ToolbarItem(placement: .topBarTrailing) {
                    AddMenu(identifier: "preview.addButton") {
                        Button {} label: { Label { Text(verbatim: "Service") } icon: { Image(icon: .scissors) } }
                        Button {} label: { Label { Text(verbatim: "Category") } icon: { Image(icon: .tag) } }
                    }
                }
            }
    }
}
#endif
