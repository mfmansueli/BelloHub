//
//  RecordThing.swift
//  BelloHub
//

import Foundation

/// One row of What to record (More canvas item 19, D292): a field of her template (the profession's or hers), or one
/// of the things every record has. Each row is one thing she writes, with one sheet and one list of suggestions.
enum RecordThing: Identifiable, Hashable, Sendable {
    case field(RecordFieldSetting)
    case builtIn(BuiltInThing)

    var id: String {
        switch self {
        case .field(let field): field.id
        case .builtIn(let thing): "builtIn|\(thing.rawValue)"
        }
    }

    /// The accessibility identifier's last part: a field's key, or the thing's name.
    var key: String {
        switch self {
        case .field(let field): field.key
        case .builtIn(let thing): thing.rawValue
        }
    }
}
