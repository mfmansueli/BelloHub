//
//  EditedTextCoordinator.swift
//  BelloHub
//

import UIKit

/// Between the system text field and the value it edits: every change goes through the value's own rules, and the field
/// shows what they answer. Closures instead of the value's type, so UIKit's delegate stays a plain class.
@MainActor
final class EditedTextCoordinator: NSObject, UITextFieldDelegate {
    /// What the rules made of an edit.
    struct Answer {
        let text: String
        let caret: Int
        /// False when nothing changed: there is nothing to undo.
        let isChange: Bool
    }

    /// A moment to go back to: the value, and how the field showed it.
    private struct Moment {
        let restoreValue: () -> Void
        let text: String
        let selection: NSRange
    }

    var apply: (TextInputEdit) -> Answer = { _ in Answer(text: "", caret: 0, isChange: false) }
    /// The text while a keyboard composes it, unformatted.
    var keepRaw: (String) -> Void = { _ in }
    var currentText: () -> String = { "" }
    /// Gives back what puts the value as it is now.
    var snapshot: () -> (() -> Void) = { {} }
    var focusChanged: (Bool) -> Void = { _ in }
    /// The focus the field was last given, so a redraw neither opens nor closes the keyboard by itself.
    var givenFocus = false

    /// Set while a keyboard composes: where the composition began.
    private var beforeComposing: Moment?

    // MARK: - Changes from outside

    /// The value changed elsewhere (another country, a save): the field follows, and Undo does not go back past it.
    func show(_ text: String, in field: EditedTextField) {
        guard field.markedTextRange == nil, field.text != text else { return }
        field.text = text
        field.edits.removeAllActions()
    }

    // MARK: - UITextFieldDelegate

    func textField(
        _ textField: UITextField, shouldChangeCharactersInRanges ranges: [NSValue], replacementString string: String
    ) -> Bool {
        guard let field = textField as? EditedTextField else { return true }
        // While a keyboard composes (marked text) the system edits; formatting then would break the composition.
        guard field.markedTextRange == nil, beforeComposing == nil else { return true }
        change(field, by: TextInputEdit.reading(
            ranges: ranges.map(\.rangeValue), replacement: string, in: field.text ?? "", selection: field.selection,
            isCut: field.isCutting
        ), from: moment(of: field))
        return false
    }

    @objc
    func editingChanged(_ field: EditedTextField) {
        if field.markedTextRange != nil {
            beforeComposing = beforeComposing ?? Moment(
                restoreValue: snapshot(), text: currentText(), selection: endOfCurrentText
            )
            keepRaw(field.text ?? "")
        } else if beforeComposing != nil || field.text != currentText() {
            finishComposing(in: field)
        }
    }

    func textFieldDidChangeSelection(_ textField: UITextField) {
        // A composition can end with no change of text: the marks go when she taps elsewhere.
        guard beforeComposing != nil, textField.markedTextRange == nil, let field = textField as? EditedTextField
        else { return }
        finishComposing(in: field)
    }

    func textFieldDidBeginEditing(_ textField: UITextField) {
        givenFocus = true
        focusChanged(true)
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        if beforeComposing != nil, let field = textField as? EditedTextField { finishComposing(in: field) }
        givenFocus = false
        focusChanged(false)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    // MARK: - Private

    private var endOfCurrentText: NSRange {
        NSRange(location: currentText().utf16.count, length: 0)
    }

    private func moment(of field: EditedTextField) -> Moment {
        Moment(restoreValue: snapshot(), text: field.text ?? "", selection: field.selection)
    }

    private func finishComposing(in field: EditedTextField) {
        let start = beforeComposing ?? Moment(
            restoreValue: snapshot(), text: currentText(), selection: endOfCurrentText
        )
        beforeComposing = nil
        // The system kept its own steps while it composed; they point at text that is gone.
        field.edits.removeAllActions()
        change(field, by: TextInputEdit(
            kind: .replaceAll, selection: field.selection, replacement: field.text ?? ""
        ), from: start)
    }

    private func change(_ field: EditedTextField, by edit: TextInputEdit, from start: Moment) {
        let answer = apply(edit)
        if field.text != answer.text { field.text = answer.text }
        field.selection = NSRange(location: answer.caret, length: 0)
        if answer.isChange || start.text != answer.text { offerUndo(to: start, in: field) }
    }

    /// Undo gives back the text, the caret and the rest of the value (its country) as they were; nothing is formatted
    /// again. Redo is the undo of that.
    private func offerUndo(to moment: Moment, in field: EditedTextField) {
        field.edits.registerUndo(withTarget: self) { [weak field] coordinator in
            MainActor.assumeIsolated {
                guard let field else { return }
                coordinator.offerUndo(to: coordinator.moment(of: field), in: field)
                moment.restoreValue()
                field.text = moment.text
                field.selection = moment.selection
            }
        }
    }
}
