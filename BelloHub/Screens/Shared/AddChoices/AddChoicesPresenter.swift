//
//  AddChoicesPresenter.swift
//  BelloHub
//

import SwiftUI

/// Presents `AddChoicesSheet` and does what she chose once the sheet has closed: a second sheet opened while the first
/// is still there never shows.
struct AddChoicesPresenter: ViewModifier {
    @Binding var isPresented: Bool
    let title: LocalizedStringKey
    let identifier: String
    let choices: () -> [AddChoice]
    var note: LocalizedStringKey?
    @State private var chosen: AddChoice?

    func body(content: Content) -> some View {
        content.belloSheet(isPresented: $isPresented, onDismiss: performChosen) {
            AddChoicesSheet(
                title: title, identifier: identifier, choices: choices(), note: note, onChoose: { chosen = $0 }
            )
        }
    }

    private func performChosen() {
        let choice = chosen
        chosen = nil
        choice?.perform()
    }
}
