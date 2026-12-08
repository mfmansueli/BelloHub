//
//  FormSendChoice.swift
//  BelloHub
//

import Foundation

/// One form she can send from "Send form" (D132): the health form (always free) or the current version of one of
/// her own forms (Pro to send, D121).
struct FormSendChoice: Identifiable, Hashable, Sendable {
    let target: FormLinkTarget
    /// Her form's title; nil for the health form, whose name is the app's.
    let title: String?
    let questionCount: Int
    /// Sending it needs Bello Hub Pro on her plan now.
    let needsPro: Bool
    /// She made it from the sheet a moment ago.
    var isNew = false
    /// When she last sent it to anyone (its newest link), for "Recently sent".
    var lastSentAt: Date?
    /// One of her consents (D188 G): signed, not answered.
    var isConsent = false
    /// The consent asks for a selfie at signing (D191).
    var asksSelfie = false

    var id: String { Self.id(of: target) }

    /// The health form's one id, whatever its version.
    static let healthID = "health"

    /// One id per form across its versions: a link of version 2 and the form now on version 3 are the same choice.
    static func id(of target: FormLinkTarget) -> String {
        target.formID?.uuidString ?? healthID
    }
}
