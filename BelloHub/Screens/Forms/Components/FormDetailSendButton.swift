//
//  FormDetailSendButton.swift
//  BelloHub
//

import SwiftUI

/// The main action of every form's detail (F6, A19-detalhe, D219): Send, which asks "Who is it for?" and opens that
/// client's chat with the link ready (D220). "Fill in here" joins it, side by side, once the in-person client mode
/// exists (P4); until then Send stands alone. Without Pro it shows a lock and opens the Pro sheet.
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
