//
//  PackageEditorMode.swift
//  BelloHub
//

import Foundation

/// What the package form is for (D184): a new package, or one she is changing or deleting. The `item` of its sheet.
enum PackageEditorMode: Identifiable, Equatable, Sendable {
    case add
    case edit(Service)

    var id: String {
        switch self {
        case .add: "add"
        case .edit(let package): package.id.uuidString
        }
    }

    var package: Service? {
        if case .edit(let package) = self { return package }
        return nil
    }
}
