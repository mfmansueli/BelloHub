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

    var id: String {
        switch target {
        case .health: "health"
        case .custom(let formID, _): formID.uuidString
        }
    }
}
