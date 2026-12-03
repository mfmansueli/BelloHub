//
//  FormNotice.swift
//  BelloHub
//

import SwiftUI

/// What happened, in one line or two, and the one link that fixes it, inside the same notice (boards 1Y, 5H, 12B).
struct FormNotice: View {
    let style: InlineNotice.Style
    let title: LocalizedStringKey
    var message: LocalizedStringKey?
    var icon: Icon?
    let actionTitle: LocalizedStringKey
    let actionIdentifier: String
    let action: () -> Void

    var body: some View {
        InlineNotice(
            style: style, title: Text(title), message: message.map { Text($0) }, icon: icon,
            action: InlineNotice.Action(title: Text(actionTitle), identifier: actionIdentifier, perform: action)
        )
    }
}
