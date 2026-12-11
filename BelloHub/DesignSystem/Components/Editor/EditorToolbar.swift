//
//  EditorToolbar.swift
//  BelloHub
//

import SwiftUI

/// The one way an editor saves (More canvas R2, D271), extracted from the services editors: the word "Save" in the top
/// corner (`ToolbarConfirmButton`), dimmed until something changed and while what she typed cannot be saved; Cancel
/// in the other corner, which asks before it drops a change (`DiscardChangesDialog`); and no swipe down while there
/// are changes. On a pushed form Back stays until she changes something, then becomes Cancel, so leaving never drops
/// her words without a question.
///
/// Put it on the editor's root inside its `NavigationStack`. Identifiers (`idPrefix` first): `.cancelButton`,
/// `.discardButton`, `.saveButton`.
struct EditorToolbar: ViewModifier {
    enum Presentation: Sendable {
        /// A sheet: Cancel is always there.
        case sheet
        /// Pushed on a stack: Back until there is a change, then Cancel.
        case pushed
    }

    let title: Text
    let hasChanges: Bool
    let canSave: Bool
    let presentation: Presentation
    let idPrefix: String
    /// Cancel without a question, or Discard after one: closes the editor unless the caller says otherwise.
    let onCancel: (() -> Void)?
    let onSave: () -> Void

    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss

    private var showsCancel: Bool { presentation == .sheet || hasChanges }

    func body(content: Content) -> some View {
        content
            .toolbar {
                if showsCancel {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .cancel, action: cancel)
                            .accessibilityIdentifier("\(idPrefix).cancelButton")
                            .keyboardShortcut(.cancelAction)
                            .discardChangesDialog(
                                isPresented: $asksDiscard, identifier: "\(idPrefix).discardButton", onDiscard: close
                            )
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    ToolbarConfirmButton(title: title, action: onSave)
                        .disabled(!hasChanges || !canSave)
                        .accessibilityIdentifier("\(idPrefix).saveButton")
                }
            }
            .navigationBarBackButtonHidden(presentation == .pushed && hasChanges)
            .interactiveDismissDisabled(hasChanges)
    }

    private func cancel() {
        if hasChanges { asksDiscard = true } else { close() }
    }

    private func close() {
        if let onCancel { onCancel() } else { dismiss() }
    }
}

extension View {
    /// Save in the corner, dimmed until `hasChanges` and while `canSave` is false; Cancel that asks before dropping
    /// a change (D271). `canSave` also covers a save already running.
    func editorToolbar(
        _ title: Text = Text("common.save"), hasChanges: Bool, canSave: Bool = true,
        presentation: EditorToolbar.Presentation = .sheet, idPrefix: String, onCancel: (() -> Void)? = nil,
        onSave: @escaping () -> Void
    ) -> some View {
        modifier(EditorToolbar(
            title: title, hasChanges: hasChanges, canSave: canSave, presentation: presentation, idPrefix: idPrefix,
            onCancel: onCancel, onSave: onSave
        ))
    }
}

#if DEBUG
#Preview {
    @Previewable @State var name = ""
    NavigationStack {
        Form { TextField(text: $name) { Text(verbatim: "Name") } }
            .editorToolbar(hasChanges: !name.isEmpty, idPrefix: "preview") {}
    }
}
#endif
