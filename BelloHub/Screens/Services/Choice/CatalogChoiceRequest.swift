//
//  CatalogChoiceRequest.swift
//  BelloHub
//

import Foundation

/// What a pushed choice list asked to do with one of her services or add-ons (PICK-2): open its editor, or delete it
/// after the confirmation of its own screen. The list's caller keeps it as state; `serviceChoiceActions` and
/// `addOnChoiceActions` answer it and set it back to nil.
enum CatalogChoiceRequest: Equatable {
    case edit(UUID)
    case delete(UUID)

    /// The service or add-on it is about.
    var id: UUID {
        switch self {
        case .edit(let id), .delete(let id): id
        }
    }
}
