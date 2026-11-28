//
//  AnchoredConfirmation.swift
//  BelloHub
//

import SwiftUI

/// The one way the app asks before an action: `scripts/check-ui-patterns.py` rule 8 fails a `.confirmationDialog`
/// anywhere else, and one put on a whole screen, a `ScrollView`, a `List` or a stack.
///
/// On iOS 26 the question is a popover whose arrow points at the view the modifier is attached to. On Account it sat
/// on the screen's `ScrollView`, so "Sign out of Bello Hub?" pointed at the middle of the screen, far from the Sign out
/// row that asked (owner, 2026-11-28). So it goes on the control that asks: the button, the toolbar button or the menu
/// it sits in. When a swipe or a long-press menu item asks, that button is gone by the time the question shows: the
/// question is then handed down to the list's rows (`anchor: .row`) and the row whose item it is carries it
/// (`confirmationRow(_:)`), so the arrow points at the row being deleted. `XCTestCase.assertAnchored` (UI tests)
/// checks that a question opens next to what asked.
extension View {
    /// Asks `title` while `isPresented` is true. Attach it to the control that sets `isPresented`.
    func anchoredConfirmation<Actions: View, Message: View>(
        _ title: Text,
        isPresented: Binding<Bool>,
        @ViewBuilder actions: () -> Actions,
        @ViewBuilder message: () -> Message
    ) -> some View {
        confirmationDialog(
            title, isPresented: isPresented, titleVisibility: .visible, actions: actions, message: message
        )
    }

    /// Asks `title` while `isPresented` is true, with no message under the title.
    func anchoredConfirmation<Actions: View>(
        _ title: Text, isPresented: Binding<Bool>, @ViewBuilder actions: () -> Actions
    ) -> some View {
        confirmationDialog(title, isPresented: isPresented, titleVisibility: .visible, actions: actions)
    }

    /// Asks about `item` while it is set; answering or dismissing sets it back to nil. `title` is read from the item as
    /// it is now (`item.map { ... } ?? Text(verbatim: "")`).
    ///
    /// - Parameter anchor: `.control` (attach it to the button that sets `item`), or `.row` / `.row(_:)` (attach it
    ///   above a list whose rows are marked with `confirmationRow(_:)`; the row with the item's key carries it).
    func anchoredConfirmation<Item: Identifiable, Actions: View, Message: View>(
        _ title: Text,
        item: Binding<Item?>,
        anchor: ConfirmationAnchor = .control,
        @ViewBuilder actions: @escaping (Item) -> Actions,
        @ViewBuilder message: @escaping (Item) -> Message
    ) -> some View {
        modifier(ItemConfirmation(item: item, anchor: anchor, title: title, actions: actions, message: message))
    }

    /// Marks one row of a list with the id of the item it shows: the questions handed down with `anchor: .row`
    /// open from this row when their item has this id.
    func confirmationRow(_ id: some Hashable) -> some View {
        modifier(ConfirmationRow(id: AnyHashable(id)))
    }
}

// MARK: - Questions about one item

/// The question about one item: presented here (`.control`), or handed down to the rows (`.row`).
private struct ItemConfirmation<Item: Identifiable, Actions: View, Message: View>: ViewModifier {
    @Binding var item: Item?
    let anchor: ConfirmationAnchor
    let title: Text
    let actions: (Item) -> Actions
    let message: (Item) -> Message

    @Environment(\.rowConfirmations) private var above

    func body(content: Content) -> some View {
        if let rowKey = anchor.rowKey {
            content.environment(\.rowConfirmations, above + [RowConfirmation { rowID in
                AnyView(Color.clear.modifier(ItemQuestion(
                    item: $item, row: (id: rowID, key: rowKey), title: title, actions: actions, message: message
                )))
            }])
        } else {
            content.modifier(ItemQuestion(item: $item, row: nil, title: title, actions: actions, message: message))
        }
    }
}

/// The dialog itself. On a row it presents only while the item's key is that row's id, and closing it never clears
/// another row's item.
private struct ItemQuestion<Item: Identifiable, Actions: View, Message: View>: ViewModifier {
    @Binding var item: Item?
    let row: (id: AnyHashable, key: (Any) -> AnyHashable?)?
    let title: Text
    let actions: (Item) -> Actions
    let message: (Item) -> Message

    func body(content: Content) -> some View {
        content.confirmationDialog(
            title,
            isPresented: Binding(get: { shown != nil }, set: { if !$0, shown != nil { item = nil } }),
            titleVisibility: .visible,
            presenting: shown,
            actions: actions,
            message: message
        )
    }

    /// The item while it is this view's to ask about.
    private var shown: Item? {
        guard let item else { return nil }
        guard let row else { return item }
        return row.key(item) == row.id ? item : nil
    }
}

// MARK: - Rows

/// One question handed down to the rows: the invisible view that carries it on the row with a given id.
private struct RowConfirmation {
    let carrier: @MainActor (AnyHashable) -> AnyView
}

/// A row carries every question handed down to it, each on a clear background the size of the row, so the popover's
/// arrow points at the row.
private struct ConfirmationRow: ViewModifier {
    let id: AnyHashable

    @Environment(\.rowConfirmations) private var questions

    func body(content: Content) -> some View {
        content.background {
            ForEach(questions.indices, id: \.self) { index in
                questions[index].carrier(id).allowsHitTesting(false).accessibilityHidden(true)
            }
        }
    }
}

private struct RowConfirmationsKey: EnvironmentKey {
    static var defaultValue: [RowConfirmation] { [] }
}

private extension EnvironmentValues {
    /// The questions handed down to the rows below (`anchor: .row`), outermost first.
    var rowConfirmations: [RowConfirmation] {
        get { self[RowConfirmationsKey.self] }
        set { self[RowConfirmationsKey.self] = newValue }
    }
}

#Preview {
    @Previewable @State var asks = false
    List {
        Text(verbatim: "Details")
        Button { asks = true } label: { Text(verbatim: "Sign out") }
            .anchoredConfirmation(Text(verbatim: "Sign out of Bello Hub?"), isPresented: $asks) {
                Button(role: .destructive) {} label: { Text(verbatim: "Sign out") }
            }
    }
}
