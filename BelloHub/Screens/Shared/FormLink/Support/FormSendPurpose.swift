//
//  FormSendPurpose.swift
//  BelloHub
//

import Foundation

/// What the send sheet sends (D188, H2): a form to answer ("Send form": the health form and her forms of questions),
/// or a consent to sign ("Ask for a signature": her consents by link, G). The same sheet, link system and send button.
enum FormSendPurpose: Hashable, Sendable {
    case forms
    case signature

    /// The purpose of sending one of her forms: a consent asks for a signature.
    init(_ form: CustomForm) {
        self = form.kind == .consent ? .signature : .forms
    }
}
