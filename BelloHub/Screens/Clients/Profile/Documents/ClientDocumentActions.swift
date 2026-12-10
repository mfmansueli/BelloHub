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
    /// "Ask for a signature" (D188 H2.3): the send sheet listing her consents. Nil until consents by link exist (F6),
    /// and the Add sheet leaves the choice out.
    var askSignature: (() -> Void)?
    /// A consent signed by link or in person opens its signed copy (D188 12.4) instead of the paper's sheet.
    var openConsentCopy: ((UUID) -> Void)?
    /// "Fill in a form" / "Sign a consent" here, in client mode (F7, P4); nil leaves them out of the Add sheet.
    var fillHere: ((CustomFormKind) -> Void)?
}
