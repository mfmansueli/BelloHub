//
//  FloatingDock.swift
//  BelloHub
//

import SwiftUI

/// The bar that floats over a page on its own rounded surface (D163, R5), with the page scrolling behind it: the visit,
/// the forms, and the way in (welcome, sign-in, the setup; D166). One shape, so every step ends in the same place. Put
/// it in `safeAreaInset(edge: .bottom)`. Its buttons stand where a bar with the screen's margins would put them. It
/// reports its height (`FloatingDockHeight`), so a toast floats above it.
struct FloatingDock<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(Spacing.sm)
            .frame(maxWidth: .infinity)
            .background(Palette.surface, in: shape)
            .overlay { shape.strokeBorder(Palette.roundEdge, lineWidth: 1) }
            .environment(\.isOnMist, false)
            .padding(.horizontal, Spacing.row)
            .padding(.vertical, Spacing.sm)
            // It always takes the height its buttons need.
            .fixedSize(horizontal: false, vertical: true)
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: FloatingDockHeight.self, value: proxy.size.height)
                }
            }
            .motionBar()
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Radius.dock, style: .continuous) }
}
