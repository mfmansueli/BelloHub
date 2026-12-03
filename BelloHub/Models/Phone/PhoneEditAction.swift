//
//  PhoneEditAction.swift
//  BelloHub
//

/// What the person did in the field.
enum PhoneEditAction: String, CaseIterable, Sendable {
    case insert
    case backspace
    case deleteForward
    case paste
    case autofill
    case cut
    /// The whole text is new (a composition ended): the replacement is the text and the selection is the caret in it.
    case replaceAll
}
