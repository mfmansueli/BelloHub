//
//  ToolbarConfirmButton.swift
//  BelloHub
//

import SwiftUI

/// The one confirming action of a sheet or a form in its toolbar ("Save", "Add", or a check that only closes it): the
/// system's own prominent glass, in the primary action's orange, as the approved prototype draws it. The label keeps
/// the measured `onAction`, because the system's white on this orange is under 4.5:1. With no title it is the check,
/// read as "Done" or as `spoken`. Answers to Return.
struct ToolbarConfirmButton: View {
    var title: Text?
    /// What VoiceOver says for the check.
    var spoken = Text("common.done")
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(role: .confirm, action: action) {
            label.foregroundStyle(isEnabled ? Palette.onAction : Palette.ink3)
        }
        // Said here, not left to the role: the role's own prominent glass took the app's graphite tint and drew the
        // dark label on black (seen in the boards' pictures, 2026-12-03).
        .buttonStyle(.glassProminent)
        .tint(Palette.action)
        .keyboardShortcut(.defaultAction)
    }

    @ViewBuilder
    private var label: some View {
        if let title {
            title
        } else {
            Label { spoken } icon: { Image(icon: .check) }
                .labelStyle(.iconOnly)
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        Palette.bg
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ToolbarConfirmButton(title: Text(verbatim: "Save")) {}
                }
                ToolbarItem(placement: .bottomBar) {
                    ToolbarConfirmButton {}
                }
            }
    }
}
#endif
