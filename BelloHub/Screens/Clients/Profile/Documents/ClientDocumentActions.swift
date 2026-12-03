//
//  ClientDocumentActions.swift
//  BelloHub
//

import Foundation

/// What the rows of Documents open.
struct ClientDocumentActions {
    /// A health form's answers on the Health screen (CLI-08).
    let openForm: (UUID) -> Void
    let sendForm: () -> Void
    let export: () -> Void
    let openLink: (String) -> Void
    let openAnswer: (UUID) -> Void
    /// A sheet saved something: the record reads the vault again.
    let changed: () -> Void
}
