//
//  FormLinkContent.swift
//  BelloHub
//

import Foundation

/// What one link publishes (`createFormLink`, forms-link-contract.md): her health form (the server serves her
/// published one), one version of one of her forms of questions (`PublicForm`), or one version of one of her consents
/// (`PublicConsent`, D188 G). Never more than one: the server refuses a form and a consent together.
enum FormLinkContent: Hashable, Sendable {
    case health
    case form(PublicForm)
    case consent(PublicConsent)

    var form: PublicForm? {
        if case .form(let form) = self { return form }
        return nil
    }

    var consent: PublicConsent? {
        if case .consent(let consent) = self { return consent }
        return nil
    }
}
