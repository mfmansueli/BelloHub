//
//  AboutClientActions.swift
//  BelloHub
//

import Foundation

/// What About opens.
struct AboutClientActions {
    /// The lists: allergies, sensitivities, preferences, requests.
    let editLists: () -> Void
    let editNote: () -> Void
    /// Fills in a field, or opens one she switched off.
    let open: (ClientFieldRows.Row) -> Void
    /// Everything still empty, to choose from.
    let add: () -> Void

    func perform(_ target: AboutClientRow.Target) {
        switch target {
        case .lists: editLists()
        case .note: editNote()
        case .field(let field): open(field)
        }
    }
}
