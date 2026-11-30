//
//  View+ScrollEdge.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// The one top scroll edge of the app (D139d): the system's hard edge effect, so a scrolled page slides under the
    /// navigation bar and its words never show between the floating glass back and ⋯ buttons (owner, 2026-11-30: the
    /// record's "Dados  Editar" read between them). iOS 26's default soft edge only blurs the status bar's strip on
    /// the dark background; the hard edge gives the bar the page's own backing. Set once where the app's views start
    /// (`RootView`) and on every sheet and cover (`belloSheet`, `belloFullScreenCover`), so every scroll view under a
    /// system bar has it and no screen sets it by hand.
    func belloScrollEdge() -> some View {
        scrollEdgeEffectStyle(.hard, for: .top)
    }
}
