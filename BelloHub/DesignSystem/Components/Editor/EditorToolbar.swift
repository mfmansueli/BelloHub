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
/// While a save runs the word says "Saving…" and Cancel and the swipe wait; after a failed one it says "Try again",
/// with what she typed still there (boards 14I-14J): the sheet closes only once the write is confirmed. An action sheet
/// (Pause) or a new item that is valid as it opens sets `needsChange` off: the word is lit while `canSave`.
///
/// A save that asks first ("Change your booking address?", SET-05) passes its question as `saveQuestion`, a modifier
/// put on the corner Save itself, so the question opens from the word she tapped (rule 8, `anchoredConfirmation`).
///
/// Put it on the editor's root inside its `NavigationStack`. Identifiers (`idPrefix` first): `.cancelButton`,
/// `.discardButton`, `.saveButton`.
struct EditorToolbar<SaveQuestion: ViewModifier>: ViewModifier {
    let title: Text
    let hasChanges: Bool
    let canSave: Bool
    let presentation: EditorPresentation
    /// Off: the word is lit without a change (an action such as Pause, a new item valid as it opens).
    let needsChange: Bool
    /// A save under way: "Saving…", and nothing closes the editor.
    let isSaving: Bool
    /// The last save failed: "Try again".
    let hasFailed: Bool
    let idPrefix: String
    /// Cancel without a question, or Discard after one: closes the editor unless the caller says otherwise.
    let onCancel: (() -> Void)?
    let onSave: () -> Void
    /// On the corner Save: a question the save asks first opens from it (`EmptyModifier` when it asks nothing).
    let saveQuestion: SaveQuestion

    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss

    private var showsCancel: Bool { presentation == .sheet || hasChanges }

    func body(content: Content) -> some View {
        content
            .toolbar {
                if showsCancel {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .cancel, action: cancel)
                            .disabled(isSaving)
                            .accessibilityIdentifier("\(idPrefix).cancelButton")
                            .keyboardShortcut(.cancelAction)
                            .discardChangesDialog(
                                isPresented: $asksDiscard, identifier: "\(idPrefix).discardButton", onDiscard: close
                            )
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    ToolbarConfirmButton(title: word, action: onSave)
                        .disabled((needsChange && !hasChanges) || !canSave || isSaving)
                        .accessibilityIdentifier("\(idPrefix).saveButton")
                        .modifier(saveQuestion)
                }
            }
            .navigationBarBackButtonHidden(presentation == .pushed && hasChanges)
            .interactiveDismissDisabled(hasChanges || isSaving)
    }

    private var word: Text {
        if isSaving { return Text("common.saving") }
        if hasFailed { return Text("common.tryAgain") }
        return title
    }

    private func cancel() {
        if hasChanges { asksDiscard = true } else { close() }
    }

    private func close() {
        if let onCancel { onCancel() } else { dismiss() }
    }
}

extension View {
    /// Save in the corner, dimmed until `hasChanges` (unless `needsChange` is off) and while `canSave` is false;
    /// Cancel that asks before dropping a change (D271). `isSaving` says "Saving…" and holds the editor open;
    /// `hasFailed` says "Try again".
    func editorToolbar(
        _ title: Text = Text("common.save"), hasChanges: Bool, canSave: Bool = true, needsChange: Bool = true,
        isSaving: Bool = false, hasFailed: Bool = false, presentation: EditorPresentation = .sheet,
        idPrefix: String, onCancel: (() -> Void)? = nil, onSave: @escaping () -> Void
    ) -> some View {
        editorToolbar(
            title, hasChanges: hasChanges, canSave: canSave, needsChange: needsChange, isSaving: isSaving,
            hasFailed: hasFailed, presentation: presentation, idPrefix: idPrefix, onCancel: onCancel,
            saveQuestion: EmptyModifier(), onSave: onSave
        )
    }

    /// The same, with a question the save asks first (`saveQuestion`, put on the corner Save so it opens from it).
    func editorToolbar<SaveQuestion: ViewModifier>(
        _ title: Text = Text("common.save"), hasChanges: Bool, canSave: Bool = true, needsChange: Bool = true,
        isSaving: Bool = false, hasFailed: Bool = false, presentation: EditorPresentation = .sheet,
        idPrefix: String, onCancel: (() -> Void)? = nil, saveQuestion: SaveQuestion, onSave: @escaping () -> Void
    ) -> some View {
        modifier(EditorToolbar(
            title: title, hasChanges: hasChanges, canSave: canSave, presentation: presentation,
            needsChange: needsChange, isSaving: isSaving, hasFailed: hasFailed, idPrefix: idPrefix,
            onCancel: onCancel, onSave: onSave, saveQuestion: saveQuestion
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
