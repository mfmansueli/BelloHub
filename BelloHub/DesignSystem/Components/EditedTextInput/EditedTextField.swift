//
//  EditedTextField.swift
//  BelloHub
//

import UIKit

/// The system text field of an `EditedTextInput`. Its box is the whole field, so a tap anywhere in it starts typing.
final class EditedTextField: UITextField {
    /// True while the system's Cut runs: it proposes the same empty replacement as Backspace.
    private(set) var isCutting = false
    /// Its own list: setting `text` from code empties the system's, and Undo must give back what she saw.
    let edits = UndoManager()

    override var undoManager: UndoManager? { edits }

    override func cut(_ sender: Any?) {
        isCutting = true
        super.cut(sender)
        isCutting = false
    }

    override func textRect(forBounds bounds: CGRect) -> CGRect { inside(super.textRect(forBounds: bounds)) }

    override func editingRect(forBounds bounds: CGRect) -> CGRect { inside(super.editingRect(forBounds: bounds)) }

    private func inside(_ bounds: CGRect) -> CGRect { bounds.insetBy(dx: Spacing.md, dy: 0) }

    // MARK: - Selection

    /// The selection in UTF-16 units; the end of the text when there is none.
    var selection: NSRange {
        get {
            guard let selectedTextRange else { return NSRange(location: (text ?? "").utf16.count, length: 0) }
            return NSRange(
                location: offset(from: beginningOfDocument, to: selectedTextRange.start),
                length: offset(from: selectedTextRange.start, to: selectedTextRange.end)
            )
        }
        set {
            guard let start = position(from: beginningOfDocument, offset: newValue.location),
                  let end = position(from: start, offset: newValue.length) else { return }
            selectedTextRange = textRange(from: start, to: end)
        }
    }
}
