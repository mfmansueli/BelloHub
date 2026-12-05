//
//  VisitToCloseButtons.swift
//  BelloHub
//

import SwiftUI

/// The three ways a past visit still marked as booked ends, for Home's "To sort out" and the Alerts card: small buttons
/// side by side with the canvas's short words (inicio-2026-12, "As três opções"), one under the other when a word does
/// not fit (a long language, a large text size). VoiceOver says the full words ("Mark as completed", "Cancel
/// appointment"); Voice Control takes the short word on screen as well.
struct VisitToCloseButtons: View {
    /// The row's identifier: the buttons are `<identifier>.complete`, `.noShow` and `.cancel`.
    let identifier: String
    let isClosing: Bool
    let onComplete: () -> Void
    let onNoShow: () -> Void
    let onCancel: () -> Void

    var body: some View {
        FittingRow(fillsWidth: true) {
            Button(action: onComplete) { Text("toClose.action.complete") }
                .buttonStyle(.belloCompactSecondary)
                .accessibilityLabel(Text("appointment.action.complete"))
                .accessibilityInputLabels([Text("toClose.action.complete"), Text("appointment.action.complete")])
                .accessibilityIdentifier("\(identifier).complete")
            Button(action: onNoShow) { Text("toClose.action.noShow") }
                .buttonStyle(.belloCompactSecondary)
                .accessibilityLabel(Text("appointment.action.noShow"))
                .accessibilityInputLabels([Text("toClose.action.noShow"), Text("appointment.action.noShow")])
                .accessibilityIdentifier("\(identifier).noShow")
            // The first step: the cancel sheet the host opens asks before anything changes.
            Button(role: .destructive, action: onCancel) { Text("toClose.action.cancel") }
                .buttonStyle(.belloCompactDestructive)
                .accessibilityLabel(Text("appointment.action.cancel"))
                .accessibilityInputLabels([Text("toClose.action.cancel"), Text("appointment.action.cancel")])
                .accessibilityIdentifier("\(identifier).cancel")
        }
        .disabled(isClosing)
    }
}

#Preview {
    VisitToCloseButtons(identifier: "preview", isClosing: false, onComplete: {}, onNoShow: {}, onCancel: {})
        .padding()
        .background { MistBackdrop() }
}
