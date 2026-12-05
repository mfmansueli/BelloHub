//
//  PhoneFieldChange+TextInput.swift
//  BelloHub
//

import Foundation

extension PhoneFieldChange {
    /// What the engine calls a change of the text view. It treats AutoFill as a paste, and so does the view.
    init(_ edit: TextInputEdit) {
        let action: PhoneEditAction = switch edit.kind {
        case .insert: .insert
        case .backspace: .backspace
        case .deleteForward: .deleteForward
        case .paste: .paste
        case .remove: .cut
        case .replaceAll: .replaceAll
        }
        self.init(
            action: action, start: edit.selection.location, end: NSMaxRange(edit.selection),
            replacement: edit.replacement
        )
    }
}
