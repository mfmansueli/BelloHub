//
//  AddOptionChip.swift
//  BelloHub
//

import SwiftUI

/// The dashed "+ New option" chip at the end of a row of options. One line at every text size, an empty row of options
/// included (owner, IMG_7885: it drew as a tall, narrow capsule with no words at a larger text size).
struct AddOptionChip: View {
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label { Text("optionAdd.chip") } icon: { Image(icon: .plus) }
        }
        .buttonStyle(.belloAddChip)
        .accessibilityIdentifier(identifier)
    }
}
