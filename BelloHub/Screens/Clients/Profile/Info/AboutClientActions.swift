//
//  AboutClientActions.swift
//  BelloHub
//

import Foundation

/// What About opens.
struct AboutClientActions {
    /// One list (allergies, sensitivities, preferences, requests), in its own sheet (CV-SO3).
    let editList: (KnowledgeSection) -> Void
    let editNote: () -> Void
    /// Fills in a field, or opens one she switched off.
    let open: (ClientFieldRows.Row) -> Void
    /// Everything still empty, to choose from.
    let add: () -> Void

    func perform(_ target: AboutClientRow.Target) {
        switch target {
        case .list(let section): editList(section)
        case .note: editNote()
        case .field(let field): open(field)
        }
    }
}
