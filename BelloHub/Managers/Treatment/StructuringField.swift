//
//  StructuringField.swift
//  BelloHub
//

import Foundation

/// One field the structuring may fill: the template's key, its name in her language and its kind.
struct StructuringField: Equatable, Sendable {
    let key: String
    let name: String
    let kind: RecordFieldKind
}
