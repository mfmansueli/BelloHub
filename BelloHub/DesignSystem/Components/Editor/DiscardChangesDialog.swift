//
//  DiscardChangesDialog.swift
//  BelloHub
//

import SwiftUI

/// The question before an editor drops what she typed (SET-14): with changes, the editor's Cancel asks "Discard your
/// changes?" first; without changes Cancel closes at once. The same words as the client form and Language and region,
/// so every editor asks the same way. It goes on the Cancel button itself, so the question opens from that button
/// (`anchoredConfirmation`); the sheet keeps `.interactiveDismissDisabled(hasChanges)` so it cannot be swiped away
/// with changes. `SheetHeader` takes it as its close button's question, and `editorToolbar` puts it on its own Cancel.
struct DiscardChangesDialog: ViewModifier {
    @Binding var isPresented: Bool
    let identifier: String
    let onDiscard: () -> Void

    func body(content: Content) -> some View {
        content.anchoredConfirmation(Text("clientForm.discard.title"), isPresented: $isPresented) {
            Button(role: .destructive, action: onDiscard) { Text("clientForm.discard.confirm") }
                .accessibilityIdentifier(identifier)
            Button(role: .cancel) {} label: { Text("clientForm.discard.keep") }
        }
    }
}

extension View {
    /// Asks before `onDiscard` drops an editor's changes. Attach it to the editor's Cancel button and set
    /// `isPresented` from that button when there are changes; `identifier` names the Discard button for UI tests.
    func discardChangesDialog(
        isPresented: Binding<Bool>, identifier: String, onDiscard: @escaping () -> Void
    ) -> some View {
        modifier(DiscardChangesDialog(isPresented: isPresented, identifier: identifier, onDiscard: onDiscard))
    }
}
