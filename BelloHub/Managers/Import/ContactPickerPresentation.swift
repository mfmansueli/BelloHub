//
//  ContactPickerPresentation.swift
//  BelloHub
//

/// What the contact picker host does when the import asks for the picker or stops asking: show it once, close it, or
/// leave it as it is. Pure, so the rule that keeps one picker on screen at a time is tested without UIKit.
enum ContactPickerPresentation: Equatable, Sendable {
    case present
    case dismiss
    case none

    /// `isRequested`: the import wants the picker on screen. `isShowing`: the host has a picker up that has not
    /// answered yet.
    static func action(isRequested: Bool, isShowing: Bool) -> ContactPickerPresentation {
        switch (isRequested, isShowing) {
        case (true, false): .present
        case (false, true): .dismiss
        default: .none
        }
    }
}
