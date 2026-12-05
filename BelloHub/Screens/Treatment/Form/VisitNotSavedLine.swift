//
//  VisitNotSavedLine.swift
//  BelloHub
//

import SwiftUI

/// What "Register visit" says when a save did not work (10P; board 19): the toast's pill, kept just above the bottom
/// bar with Try again, so it stays in view wherever she has scrolled to; at the top of the form it scrolled away with
/// the fields. It stays until a save works, so it has no swipe to dismiss. Everything else about saving is the screen's
/// subtitle (`VisitAutosaveText`).
struct VisitNotSavedLine: View {
    let onRetry: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        ToastPill(
            glyph: .problem,
            message: LocalizedStringResource("visitForm.autosave.failed").resolved(in: locale),
            actionTitle: LocalizedStringResource("treatmentFlow.retry").resolved(in: locale),
            identifierPrefix: "visitForm.autosave",
            onAction: onRetry,
            canSwipeAway: false
        )
        .padding(.horizontal, Spacing.gutter)
        .accessibilityIdentifier("visitForm.autosave")
    }
}
