//
//  ServiceEditorMode.swift
//  BelloHub
//

import Foundation

/// What the service form is for: a new service (in a category she just made, D182), one she is changing or deleting,
/// or one opened from its "No price yet" row, which starts on the price with the field in focus (E3). It is the `item`
/// of the sheet, so SwiftUI builds a fresh form (and fresh field state) for each service.
enum ServiceEditorMode: Identifiable, Equatable, Sendable {
    case add
    case addInCategory(String)
    case edit(Service)
    /// The service waits for its value: the form opens with the value field focused.
    case editValue(Service)

    var id: String {
        switch self {
        case .add: "add"
        case .addInCategory(let category): "add." + category
        case .edit(let service): service.id.uuidString
        case .editValue(let service): "value." + service.id.uuidString
        }
    }

    /// The service being edited, nil when adding.
    var service: Service? {
        switch self {
        case .edit(let service), .editValue(let service): service
        case .add, .addInCategory: nil
        }
    }

    /// The category a new service starts in; nil for the usual suggestion.
    var category: String? {
        if case .addInCategory(let category) = self { return category }
        return nil
    }

    /// The value field takes the focus when the form opens.
    var focusesValue: Bool {
        if case .editValue = self { return true }
        return false
    }

    /// How a row of the list opens `service`: on its value when it waits for one (`ServiceValue`), plainly otherwise.
    static func opening(_ service: Service) -> ServiceEditorMode {
        ServiceValue.isMissing(service) ? .editValue(service) : .edit(service)
    }
}
