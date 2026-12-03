//
//  AboutClientActions.swift
//  BelloHub
//

import Foundation

/// What the rows of About open.
struct AboutClientActions {
    /// The lists: allergies, sensitivities, preferences, requests.
    let editLists: () -> Void
    let editNote: () -> Void
    /// Fills in a field, or opens one she switched off.
    let open: (ClientFieldRows.Row) -> Void
    let newField: () -> Void
}
