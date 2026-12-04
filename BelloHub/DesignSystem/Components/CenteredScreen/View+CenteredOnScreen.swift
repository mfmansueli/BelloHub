//
//  View+CenteredOnScreen.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// This view as the one block of a full-screen `CenteredScreen`, on the mist (D161 E1, D166). `showsMist` off for a
    /// screen with a surface of its own (the black camera) and for a safety moment (the data did not open).
    func centeredOnScreen(showsMist: Bool = true) -> some View {
        modifier(CenteredOnScreen(showsMist: showsMist))
    }
}

private struct CenteredOnScreen: ViewModifier {
    let showsMist: Bool
    /// A screen that already draws the mist keeps the one it has.
    @Environment(\.isOnMist) private var isOnMist

    func body(content: Content) -> some View {
        CenteredScreen { content }
            .environment(\.isOnMist, isOnMist || showsMist)
            .background { if showsMist, !isOnMist { MistBackdrop() } }
    }
}
