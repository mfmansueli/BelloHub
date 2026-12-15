//
//  MenuChoiceItem.swift
//  BelloHub
//

import SwiftUI

/// One choice inside a system `Menu`, checked when chosen, with a short second line under its title (services E2,
/// FD-58). The menu draws it as one of its items, so it is not a row (`ToggleRow`); a `Picker` option inside a menu
/// shows only its first line, which is why this is a toggle.
struct MenuChoiceItem: View {
    let title: String
    let detail: String
    let isChosen: Bool
    let choose: () -> Void

    var body: some View {
        Toggle(isOn: Binding(get: { isChosen }, set: { if $0 { choose() } })) {
            Text(verbatim: title)
            Text(verbatim: detail)
        }
    }
}

#Preview {
    Menu("Menu") {
        MenuChoiceItem(title: "Show the price", detail: "The exact price, like $60", isChosen: true) {}
        MenuChoiceItem(title: "On request", detail: "You agree on the price", isChosen: false) {}
    }
    .padding()
}
