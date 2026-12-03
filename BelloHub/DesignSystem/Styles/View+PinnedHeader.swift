//
//  View+PinnedHeader.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// A sheet's own header (`SheetHeader`) that stays while its content scrolls: the system's soft edge under it, as
    /// under a navigation bar, plus the same veil (`BarVeil`), so a line that scrolls beneath never mixes with the title.
    func pinnedHeader(@ViewBuilder _ header: () -> some View) -> some View {
        let pinned = header()
            .padding(.bottom, Spacing.sm)
            .background { BarVeil.gradient.ignoresSafeArea(edges: .top) }
        return safeAreaBar(edge: .top, spacing: 0) { pinned }
    }
}
