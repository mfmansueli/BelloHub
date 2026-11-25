//
//  DiscardChangesDialog.swift
//  BelloHub
//

import SwiftUI

/// The question before an editor drops what she typed (SET-14): with changes, the sheet cannot be swiped away and its
/// Cancel asks "Discard your changes?" first; without changes Cancel closes at once. The same words as the client
/// form and Language and region, so every editor asks the same way.
private struct DiscardChangesDialog: ViewModifier {
    @Binding var isPresented: Bool
    let hasChanges: Bool
    let identifier: String
    let onDiscard: () -> Void

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasChanges)
            .confirmationDialog(
                Text("clientForm.discard.title"), isPresented: $isPresented, titleVisibility: .visible
            ) {
                Button(role: .destructive, action: onDiscard) { Text("clientForm.discard.confirm") }
                    .accessibilityIdentifier(identifier)
                Button(role: .cancel) {} label: { Text("clientForm.discard.keep") }
            }
    }
}

extension View {
    /// Keeps a sheet with unsaved changes from being swiped away and asks before `onDiscard` drops them. Set
    /// `isPresented` from the sheet's Cancel when `hasChanges`; `identifier` names the Discard button for UI tests.
    func discardChangesDialog(
        isPresented: Binding<Bool>, hasChanges: Bool, identifier: String, onDiscard: @escaping () -> Void
    ) -> some View {
        modifier(DiscardChangesDialog(
            isPresented: isPresented, hasChanges: hasChanges, identifier: identifier, onDiscard: onDiscard
        ))
    }
}
