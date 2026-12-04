//
//  View+ScrollEdge.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// The one top scroll edge of the app (D171, which changes D152): the system's hard edge, so what goes under the
    /// bar is hidden whole and nothing shows while the page is at its top. The soft edge let faint copies of the
    /// record's round buttons, their words and "1 reaction logged" show through the thin bar (FC-01, FC-80); the
    /// canvas draws a bar that covers what passes beneath. The edge also reaches under a `safeAreaBar` (the record's
    /// pinned sections, a sheet's `pinnedHeader`). The bar's own veil (`BarVeil`) keeps the title readable. Set once
    /// where the app's views start (`RootView`) and on every sheet and cover (`belloSheet`, `belloFullScreenCover`),
    /// so no screen sets it by hand.
    func belloScrollEdge() -> some View {
        scrollEdgeEffectStyle(.hard, for: .top)
    }
}
