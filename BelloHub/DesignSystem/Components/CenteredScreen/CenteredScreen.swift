//
//  CenteredScreen.swift
//  BelloHub
//

import SwiftUI

/// A screen that is one block (an empty state, a "not found", an error with its retry): the block sits a touch above
/// the middle of the space between the navigation bar and the tab bar, instead of hugging the top over a big hole. Any
/// views before the block (a notice, an intro line) stay at the top. Its root is a scroll view, so the block still
/// scrolls when the largest text sizes make it taller than the screen, pull to refresh works where the host offers it,
/// and the bars find the screen's scroll view.
///
/// Every full-screen empty state goes through this one container (`.centeredOnScreen()` for the plain case); an empty
/// state inside a section of a longer screen stays where it is.
struct CenteredScreen<Content: View>: View {
    private let spacing: CGFloat
    private let margin: CGFloat
    private let centers: Bool
    private let content: Content

    private static var verticalPadding: CGFloat { Spacing.md }

    /// `centers` off gives a plain top-aligned scroll stack (no top inset, the screens' 24 pt at the bottom), so a
    /// screen keeps this one container as its root while its content switches between the block and a list. `margin`
    /// is the side margin; 0 for a header that brings its own (the Calendar's day header), the block then pads itself.
    init(
        spacing: CGFloat = Spacing.row, margin: CGFloat = Spacing.gutter, centers: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.spacing = spacing
        self.margin = margin
        self.centers = centers
        self.content = content()
    }

    var body: some View {
        ScrollView {
            OpticalCenterLayout(spacing: spacing, centersLast: centers, measuresWithFirst: true) {
                // The height she sees, read by the layout itself: the scroll view's visible height is the space
                // between the bars on a tab, a pushed screen, a sheet and the Calendar's day page. Measured into a
                // `@State` (a `GeometryReader` or `onScrollGeometryChange`) instead, the Calendar's day pages left its
                // toolbar menu dead about one time in three (Block time did nothing, 2026-11-29).
                Color.clear.containerRelativeFrame(.vertical) { length, _ in
                    max(0, length - topPadding - bottomPadding)
                }
                content
            }
            .padding(.horizontal, margin)
            .padding(.top, topPadding)
            .padding(.bottom, bottomPadding)
        }
    }

    private var topPadding: CGFloat { centers ? Self.verticalPadding : 0 }

    private var bottomPadding: CGFloat { centers ? Self.verticalPadding : Spacing.lg }
}

extension View {
    /// This view as the one block of a full-screen `CenteredScreen`.
    func centeredOnScreen() -> some View {
        CenteredScreen { self }
    }
}
