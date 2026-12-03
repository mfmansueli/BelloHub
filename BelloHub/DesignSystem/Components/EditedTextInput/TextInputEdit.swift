//
//  TextInputEdit.swift
//  BelloHub
//

import Foundation

/// One change a person makes in an `EditedTextInput`, read from what UIKit proposes. Positions are UTF-16 units of the
/// text before the change. Pure, so the reading is tested without a view.
struct TextInputEdit: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case insert
        case backspace
        case deleteForward
        /// More than one character at once: a paste, a drop, AutoFill, dictation.
        case paste
        /// A selection or a word that goes, with nothing in its place.
        case remove
        /// The replacement is the whole new text, and the selection is the caret in it.
        case replaceAll
    }

    let kind: Kind
    let selection: NSRange
    let replacement: String

    /// `ranges` are what UIKit would replace; `selection` is the one in the field. With nothing selected UIKit proposes
    /// the character before the caret for Backspace and the one after it for Delete, so the place tells them apart.
    static func reading(
        ranges: [NSRange], replacement: String, in text: String, selection: NSRange, isCut: Bool = false
    ) -> TextInputEdit {
        guard ranges.count < 2 else { return replacing(ranges, with: replacement, in: text) }
        let range = ranges.first ?? selection
        guard replacement.isEmpty else {
            return TextInputEdit(
                kind: replacement.count > 1 ? .paste : .insert, selection: range, replacement: replacement
            )
        }
        if isCut { return TextInputEdit(kind: .remove, selection: range, replacement: "") }
        if selection.length > 0 {
            // Backspace and Delete on a selection propose the selection itself.
            let kind: Kind = range == selection ? .backspace : .remove
            return TextInputEdit(kind: kind, selection: range, replacement: "")
        }
        guard isOneCharacter(range, of: text) else {
            return TextInputEdit(kind: .remove, selection: range, replacement: "")
        }
        return TextInputEdit(
            kind: range.location >= selection.location ? .deleteForward : .backspace, selection: selection,
            replacement: ""
        )
    }

    private static func isOneCharacter(_ range: NSRange, of text: String) -> Bool {
        let text = text as NSString
        guard range.length > 0, NSMaxRange(range) <= text.length else { return range.length == 0 }
        return text.rangeOfComposedCharacterSequence(at: range.location) == range
    }

    /// Text of two directions can be selected as several ranges: they go together, and the new text takes the first's
    /// place.
    private static func replacing(_ ranges: [NSRange], with replacement: String, in text: String) -> TextInputEdit {
        let sorted = ranges.sorted { $0.location < $1.location }
        let changed = NSMutableString(string: text)
        for range in sorted.dropFirst().reversed() { changed.deleteCharacters(in: range) }
        let first = sorted[0]
        changed.replaceCharacters(in: first, with: replacement)
        let caret = first.location + (replacement as NSString).length
        return TextInputEdit(
            kind: .replaceAll, selection: NSRange(location: caret, length: 0), replacement: String(changed)
        )
    }
}
