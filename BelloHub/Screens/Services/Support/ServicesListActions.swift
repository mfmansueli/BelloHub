//
//  ServicesListActions.swift
//  BelloHub
//

import Foundation

/// What the blocks of the Services list ask the screen to do: open a sheet, ask before deleting, or start reordering.
/// The screen owns the sheets and the questions, so the blocks only call these.
struct ServicesListActions {
    /// Opens a service or a package, on its value when it waits for one.
    let open: (Service) -> Void
    /// Asks before deleting a service or a package.
    let delete: (Service) -> Void
    /// "New service here" and an empty category's "Add service": a new service in that category.
    let newService: (String) -> Void
    let renameCategory: (String) -> Void
    /// Asks before deleting a category.
    let deleteCategory: (String) -> Void
    /// "Reorder" in a row's long-press menu: the list's edit mode (L8, L9).
    let reorder: () -> Void
}
