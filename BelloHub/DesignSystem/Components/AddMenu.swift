//
//  AddMenu.swift
//  BelloHub
//

import SwiftUI

/// The one Add of a list (More canvas R4, D272), extracted from Services' Add (D262): "+ Add" in the top corner, the
/// plus before the word as every board draws it (L1, MR-C2, CV-EN2; FD-47); a native menu when more than one thing can
/// be added, a plain button when only one can. Reorder is not here: it
/// lives in the rows' long-press menu. Put it in a `ToolbarItem(placement: .topBarTrailing)`.
struct AddMenu<Items: View>: View {
    let identifier: String
    /// True outside a toolbar (a section title): there it reads as every section title's Add, the accent "+ Add" link
    /// (CV-DO1: the bare word drew in plain ink), and the label itself takes the 44 pt target (the word alone answered
    /// in 30 x 20 pt, W8 audit). A toolbar sizes and colors its items already.
    var fillsTarget = false
    @ViewBuilder let items: Items

    var body: some View {
        Menu { items } label: {
            if fillsTarget {
                Label { Text("common.add") } icon: { Image(icon: .plus) }
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.roseText)
                    .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                    .contentShape(Rectangle())
            } else {
                AddMenuLabel()
            }
        }
        .accessibilityIdentifier(identifier)
    }
}

extension AddMenu where Items == EmptyView {
    /// Only one thing can be added: the same word, as a button.
    static func single(identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { AddMenuLabel() }
            .accessibilityIdentifier(identifier)
    }
}

/// "+ Add" in the corner. Not a `Label`: a toolbar draws a label's icon alone, even with `.titleAndIcon` (FD-47, the
/// client picker showed a bare "+"), so the plus and the word are two views side by side, read as the one word "Add".
private struct AddMenuLabel: View {
    var body: some View {
        HStack(spacing: Spacing.xs) {
            Image(icon: .plus).accessibilityHidden(true)
            Text("common.add")
        }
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
