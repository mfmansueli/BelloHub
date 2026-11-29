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
        // The height she sees: the reader's size less the safe area it still carries. On a tab or a pushed screen the
        // reader already sits between the bars; under a parent that reaches under them (the Calendar's pager) the
        // insets name the bars. The scroll view's own geometry (container less content insets) was tried first and
        // matched the bars on no host: the block sat up to 165 pt high on the tabs and ran under the tab bar on the
        // Calendar's day page.
        GeometryReader { proxy in
            let visible = proxy.size.height - proxy.safeAreaInsets.top - proxy.safeAreaInsets.bottom
            ScrollView {
                OpticalCenterLayout(
                    minHeight: max(0, visible - 2 * Self.verticalPadding), spacing: spacing, centersLast: centers
                ) {
                    content
                }
                .padding(.horizontal, margin)
                .padding(.vertical, Self.verticalPadding)
            }
        }
    }
}

extension View {
    /// This view as the one block of a full-screen `CenteredScreen`.
    func centeredOnScreen() -> some View {
        CenteredScreen { self }
    }
}
