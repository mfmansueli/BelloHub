//
//  FormDetailSendButton.swift
//  BelloHub
//

import SwiftUI

/// The main action of every form's detail (F6, A19-detalhe, D219): Send, which asks "Who is it for?" and opens that
/// client's chat with the link ready (D220). On a form or consent "Fill in here" sits beside it
/// (`FormDetailActions`, P4); the health form's detail has Send alone. Without Pro it shows a lock and opens the Pro
/// sheet.
struct FormDetailSendButton: View {
    let title: LocalizedStringKey
    var hint: LocalizedStringKey?
    var isLocked = false
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label { Text(title) } icon: { Image(icon: isLocked ? .lock : .send) }
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.belloPrimary)
        .accessibilityHint(hint.map { Text($0) } ?? Text(verbatim: ""))
        .accessibilityIdentifier(identifier)
    }
}
