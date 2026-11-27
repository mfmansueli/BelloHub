//
//  ReorderMenuItems.swift
//  BelloHub
//

import SwiftUI

/// Move up, Move down and Move to top as menu buttons, for a row's context menu (`ReorderActions` puts them there,
/// under the row's own actions). A step that does nothing at this row is shown disabled.
struct ReorderMenuItems: View {
    let index: Int
    let count: Int
    let move: (IndexSet, Int) -> Void

    var body: some View {
        ForEach(ReorderStep.menuSteps(count: count), id: \.self) { step in
            let destination = step.destination(from: index, count: count)
            Button {
                if let destination { move(IndexSet(integer: index), destination) }
            } label: {
                Label { Text(step.title) } icon: { Image(icon: step.icon) }
            }
            .disabled(destination == nil)
            .accessibilityIdentifier(step.identifier)
        }
    }
}
