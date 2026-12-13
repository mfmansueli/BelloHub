//
//  ThingSheet.swift
//  BelloHub
//

import SwiftUI

/// The sheet a row of What to record opens: a field of her template (new or existing) or one of the app's own things.
struct ThingSheet: View {
    let mode: ThingSheetMode
    let viewModel: RecordTemplateViewModel

    var body: some View {
        switch mode {
        case .add(let place): FieldEditorSheet(mode: .add, viewModel: viewModel, place: place)
        case .field(let field): FieldEditorSheet(mode: .edit(field), viewModel: viewModel, place: field.place)
        case .builtIn(let thing): BuiltInThingSheet(thing: thing, viewModel: viewModel)
        }
    }
}
