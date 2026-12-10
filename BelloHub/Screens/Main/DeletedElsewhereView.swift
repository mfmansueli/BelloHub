//
//  DeletedElsewhereView.swift
//  BelloHub
//

import SwiftUI

/// Shown instead of the app when her account was deleted on another of her devices (L3): the auth backend no longer
/// knows her user (`SessionService.wasDeletedElsewhere`). One title, one line and "Got it", which erases what is left
/// on this iPhone and goes to the start (sign up or sign in). Nothing to choose: a deleted account cannot come back.
struct DeletedElsewhereView: View {
    let onDone: () async -> Void

    @State private var isLeaving = false

    var body: some View {
        EmptyState(
            icon: .trash, title: "deletedElsewhere.title", message: "deletedElsewhere.message",
            actions: [
                .primary(Text("deletedElsewhere.done"), id: "deletedElsewhere.doneButton", isLoading: isLeaving) {
                    Task { await leave() }
                }
            ]
        )
        .accessibilityIdentifier("deletedElsewhere.screen")
        .centeredOnScreen(showsMist: false)
        .background(Palette.bg)
    }

    private func leave() async {
        guard !isLeaving else { return }
        isLeaving = true
        await onDone()
    }
}

#Preview {
    DeletedElsewhereView(onDone: {})
}
