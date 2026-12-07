//
//  View+PinnedHeader.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// A sheet's own header (`SheetHeader`) that stays while its content scrolls: the system's soft edge under it, as
    /// under a navigation bar, plus the same veil (`BarVeil`), so a line scrolling beneath never mixes with the title.
    /// At the accessibility text sizes it scrolls away with the content instead (D195): there the title and its line
    /// filled half the screen and hid what she came for (the patch test's result at AX5 in German and Hindi). Apply it
    /// to the sheet's `ScrollView`, whose offset it follows.
    func pinnedHeader(@ViewBuilder _ header: () -> some View) -> some View {
        modifier(PinnedHeaderModifier(header: header()))
    }
}

private struct PinnedHeaderModifier<Header: View>: ViewModifier {
    let header: Header

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// How far the content has scrolled from its top; the header moves up by as much at accessibility sizes.
    @State private var scrolled: CGFloat = 0

    private var scrollsAway: Bool { dynamicTypeSize.isAccessibilitySize }

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top
            } action: { _, offset in
                scrolled = max(offset, 0)
            }
            // The header leaves its room as it moves up; a soft edge there would blur the content that takes it.
            .scrollEdgeEffectHidden(scrollsAway, for: .top)
            .safeAreaBar(edge: .top, spacing: 0) {
                header
                    .padding(.bottom, Spacing.sm)
                    .background { BarVeil.gradient.ignoresSafeArea(edges: .top) }
                    .offset(y: scrollsAway ? -scrolled : 0)
            }
    }
}
