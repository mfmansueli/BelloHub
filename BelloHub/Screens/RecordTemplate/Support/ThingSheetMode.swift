//
//  ThingSheetMode.swift
//  BelloHub
//

import Foundation

/// Which sheet What to record opens: a new thing of the moment chosen (item 26: Add needs no menu, the segmented
/// control already said where), one of her template's fields, or one of the app's own things. The sheet's `item`, so
/// each opens fresh.
enum ThingSheetMode: Identifiable, Hashable, Sendable {
    case add(RecordFieldPlace)
    case field(RecordFieldSetting)
    case builtIn(BuiltInThing)

    var id: String {
        switch self {
        case .add(let place): "add|\(place.rawValue)"
        case .field(let field): field.id
        case .builtIn(let thing): "builtIn|\(thing.rawValue)"
        }
    }

    init(_ thing: RecordThing) {
        switch thing {
        case .field(let field): self = .field(field)
        case .builtIn(let builtIn): self = .builtIn(builtIn)
        }
    }
}
