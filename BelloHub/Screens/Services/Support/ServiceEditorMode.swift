//
//  ServiceEditorMode.swift
//  BelloHub
//

import Foundation

/// What the service form is for: a new service (in a category she just made, D182), or one she is changing or
/// deleting. It is the `item` of the sheet, so SwiftUI builds a fresh form (and fresh field state) for each service.
enum ServiceEditorMode: Identifiable, Equatable, Sendable {
    case add
    case addInCategory(String)
    case edit(Service)

    var id: String {
        switch self {
        case .add: "add"
        case .addInCategory(let category): "add." + category
        case .edit(let service): service.id.uuidString
        }
    }

    /// The service being edited, nil when adding.
    var service: Service? {
        if case .edit(let service) = self { return service }
        return nil
    }

    /// The category a new service starts in; nil for the usual suggestion.
    var category: String? {
        if case .addInCategory(let category) = self { return category }
        return nil
    }
}
