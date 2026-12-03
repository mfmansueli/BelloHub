//
//  ReorderActions.swift
//  BelloHub
//

import SwiftUI

/// Reorder without dragging (WCAG 2.5.7, docs/plans/accessibility-excellence.md section 2.1): the row's long-press
/// menu lists Move up, Move down and Move to top, then the row's own actions (8H); the same steps are named
/// accessibility actions, so VoiceOver's actions rotor, Switch Control's menu and Voice Control's "Show actions" reach
/// them with no drag. `move` is the list's `onMove` function: the order has one owner.
/// `scripts/check-accessibility.sh` fails a file with `.onMove` and no `ReorderActions`.
struct ReorderActions<RowActions: View>: ViewModifier {
    let index: Int
    let count: Int
    /// Off for a row that is a text field: a long press there places the cursor, so only the named actions are added.
    let showsMenu: Bool
    let move: (IndexSet, Int) -> Void
    @ViewBuilder let rowActions: RowActions

    @ViewBuilder
    func body(content: Content) -> some View {
        if showsMenu {
            named(content.contextMenu {
                ReorderMenuItems(index: index, count: count, move: move)
                Divider()
                rowActions
            })
        } else {
            named(content)
        }
    }

    private func named(_ view: some View) -> some View {
        view.accessibilityActions {
            ForEach(ReorderStep.available(at: index, count: count), id: \.self) { step in
                Button {
                    if let destination = step.destination(from: index, count: count) {
                        move(IndexSet(integer: index), destination)
                    }
                } label: { Text(step.title) }
            }
        }
    }
}

extension View {
    /// Move up, Move down and Move to top for the row at `index` of a list of `count` rows: in the row's context
    /// menu before `rowActions` (the swipe actions' twins), and as named accessibility actions.
    func reorderActions<RowActions: View>(
        index: Int, count: Int, showsMenu: Bool = true, move: @escaping (IndexSet, Int) -> Void,
        @ViewBuilder rowActions: () -> RowActions
    ) -> some View {
        modifier(ReorderActions(index: index, count: count, showsMenu: showsMenu, move: move, rowActions: rowActions))
    }

    /// The same with no actions of the row's own before the steps.
    func reorderActions(
        index: Int, count: Int, showsMenu: Bool = true, move: @escaping (IndexSet, Int) -> Void
    ) -> some View {
        reorderActions(index: index, count: count, showsMenu: showsMenu, move: move) { EmptyView() }
    }
}
