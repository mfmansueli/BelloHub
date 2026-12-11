//
//  FormDetailActions.swift
//  BelloHub
//

import SwiftUI

/// The two ways of a form's or consent's detail (F6, D219, P4): Send, by link to the client's phone, and "Fill in
/// here", client mode on her own iPhone. Side by side, one above the other when the words are too long for one line.
/// Without Pro both show a lock and open the plan.
struct FormDetailActions: View {
    let sendTitle: LocalizedStringKey
    var sendHint: LocalizedStringKey?
    var isLocked = false
    /// The screen's prefix: `<identifier>.send` and `<identifier>.fillHere`.
    let identifier: String
    let onSend: () -> Void
    let onFillHere: () -> Void

    var body: some View {
        // `FittingRow` measures each label whole against half the width: a ViewThatFits of an HStack let "Fill in
        // here" wrap inside its half (F6, #28).
        FittingRow(spacing: Spacing.sm, fillsWidth: true) { buttons }
    }

    @ViewBuilder
    private var buttons: some View {
        FormDetailSendButton(
            title: sendTitle, hint: sendHint, isLocked: isLocked, identifier: "\(identifier).send", action: onSend
        )
        Button(action: onFillHere) {
            Label { Text("clientMode.fillHere") } icon: { Image(icon: isLocked ? .lock : .signature) }
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.belloSecondary)
        .accessibilityHint(Text("clientMode.fillHere.hint"))
        .accessibilityIdentifier("\(identifier).fillHere")
    }
}
