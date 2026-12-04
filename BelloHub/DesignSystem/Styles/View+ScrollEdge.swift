//
//  View+ScrollEdge.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// The one top scroll edge of the app (D152): the system's soft edge, so content blurs away under the bar with no
    /// box and no line, and nothing shows while the page is at its top. The bar's own veil (`BarVeil`) keeps the title
    /// readable over what passes beneath. Set once where the app's views start (`RootView`) and on every sheet and
    /// cover (`belloSheet`, `belloFullScreenCover`), so no screen sets it by hand.
    func belloScrollEdge() -> some View {
        scrollEdgeEffectStyle(.soft, for: .top)
    }
}
