//
//  PackageEditorMode.swift
//  BelloHub
//

import Foundation

/// What the package form is for (D184): a new package, one she is changing or deleting, or one opened from its
/// "No price yet" row, which starts with the value field in focus. The `item` of its sheet.
enum PackageEditorMode: Identifiable, Equatable, Sendable {
    case add
    case edit(Service)
    /// The package waits for its value: the form opens with the value field focused.
    case editValue(Service)

    var id: String {
        switch self {
        case .add: "add"
        case .edit(let package): package.id.uuidString
        case .editValue(let package): "value." + package.id.uuidString
        }
    }

    var package: Service? {
        switch self {
        case .edit(let package), .editValue(let package): package
        case .add: nil
        }
    }

    var focusesValue: Bool {
        if case .editValue = self { return true }
        return false
    }

    /// How a row of the list opens `package`: on its value when it waits for one (`ServiceValue`), plainly otherwise.
    static func opening(_ package: Service) -> PackageEditorMode {
        ServiceValue.isMissing(package) ? .editValue(package) : .edit(package)
    }
}
