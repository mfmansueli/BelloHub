//
//  CenteredScreen.swift
//  BelloHub
//

import SwiftUI

/// A screen that is one block (an empty state, a "not found", an error with its retry): the block sits a touch above
/// the middle of the space between the navigation bar and the tab bar, instead of hugging the top over a big hole. Any
/// views before the block (a notice, an intro line) stay at the top. It is a scroll view, so the block still scrolls
/// when the largest text sizes make it taller than the screen, and pull to refresh works where the host offers it.
///
/// Every full-screen empty state goes through this one container (`.centeredOnScreen()` for the plain case); an empty
/// state inside a section of a longer screen stays where it is.
struct CenteredScreen<Content: View>: View {
    private let spacing: CGFloat
    private let margin: CGFloat
    private let centers: Bool
    private let content: Content

    @State private var visibleHeight: CGFloat = 0

    private static var verticalPadding: CGFloat { Spacing.md }

    /// `centers` off gives a plain top-aligned scroll stack, so a screen can keep one container while its content
    /// switches between the block and a list. `margin` is the side margin; 0 for a header that brings its own (the
    /// Calendar's day header), the block then pads itself.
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
            OpticalCenterLayout(
                minHeight: max(0, visibleHeight - 2 * Self.verticalPadding), spacing: spacing, centersLast: centers
            ) {
                content
            }
            .padding(.horizontal, margin)
            .padding(.vertical, Self.verticalPadding)
        }
        // The height she sees: the scroll view less the bars over it (the content insets carry the safe area).
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.containerSize.height - geometry.contentInsets.top - geometry.contentInsets.bottom
        } action: { _, height in
            visibleHeight = max(0, height)
        }
    }
}

extension View {
    /// This view as the one block of a full-screen `CenteredScreen`.
    func centeredOnScreen() -> some View {
        CenteredScreen { self }
    }
}
