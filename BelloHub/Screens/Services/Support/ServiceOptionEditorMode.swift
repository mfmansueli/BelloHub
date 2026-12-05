//
//  ServiceOptionEditorMode.swift
//  BelloHub
//

import Foundation

/// What the option form is for (D183): a new option, or one she is changing or removing. The `item` of its sheet.
enum ServiceOptionEditorMode: Identifiable, Equatable, Sendable {
    case add
    case edit(ServiceOption)

    var id: String {
        switch self {
        case .add: "add"
        case .edit(let option): option.id.uuidString
        }
    }

    var option: ServiceOption? {
        if case .edit(let option) = self { return option }
        return nil
    }
}
