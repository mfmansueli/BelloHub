//
//  AlertRowOpening.swift
//  BelloHub
//

import SwiftUI

/// What a whole `AlertRow` opens, and what VoiceOver says about it.
struct AlertRowOpening {
    enum Action {
        case route(AgendaRoute, onOpen: (() -> Void)?)
        case perform(() -> Void)
    }

    let action: Action
    let hint: Text

    /// Pushes a screen; `onOpen` also runs (the alert was seen).
    static func route(_ route: AgendaRoute, hint: Text, onOpen: (() -> Void)? = nil) -> AlertRowOpening {
        AlertRowOpening(action: .route(route, onOpen: onOpen), hint: hint)
    }

    static func perform(hint: Text, _ action: @escaping () -> Void) -> AlertRowOpening {
        AlertRowOpening(action: .perform(action), hint: hint)
    }
}
