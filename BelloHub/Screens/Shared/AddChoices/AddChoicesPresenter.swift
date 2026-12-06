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
    let groups: () -> [AddChoiceGroup]
    var note: LocalizedStringKey?
    @State private var chosen: AddChoice?

    /// One list with no headings.
    init(
        isPresented: Binding<Bool>, title: LocalizedStringKey, identifier: String, choices: @escaping () -> [AddChoice],
        note: LocalizedStringKey? = nil
    ) {
        self.init(
            isPresented: isPresented, title: title, identifier: identifier,
            groups: { [AddChoiceGroup(id: "all", choices: choices())] }, note: note
        )
    }

    /// Parts with their headings (D188 H2.1).
    init(
        isPresented: Binding<Bool>, title: LocalizedStringKey, identifier: String,
        groups: @escaping () -> [AddChoiceGroup], note: LocalizedStringKey? = nil
    ) {
        _isPresented = isPresented
        self.title = title
        self.identifier = identifier
        self.groups = groups
        self.note = note
    }

    func body(content: Content) -> some View {
        content.belloSheet(isPresented: $isPresented, onDismiss: performChosen) {
            AddChoicesSheet(
                title: title, identifier: identifier, groups: groups(), note: note, onChoose: { chosen = $0 }
            )
        }
    }

    private func performChosen() {
        let choice = chosen
        chosen = nil
        choice?.perform()
    }
}
