//
//  PagedScroller.swift
//  BelloHub
//

import SwiftUI

/// A row of full-width pages that follow the finger and settle one page at a time: the system's paging scroll view
/// (`scrollTargetBehavior(.paging)`) over a lazy stack, so only the pages near the one shown exist and the neighbours
/// are drawn as they come into view. A vertical scroll inside a page never fights the horizontal swipe (each scroll
/// view keeps to its own axis), and right-to-left languages lay the pages out from the right by themselves.
/// `position` is the page at the middle of the view (setting it shows that page); `onSettle` hears the page a swipe
/// came to rest on, once the finger is up and the page has stopped, so a swipe she takes back changes nothing.
/// Only the page shown is in the accessibility tree. Generic: the caller gives the page ids and draws each page.
struct PagedScroller<ID: Hashable, Page: View>: View {
    let pages: [ID]
    @Binding var position: ID?
    /// True when a page takes the whole height offered (a day of the calendar); false when the row is as tall as its
    /// pages (a week strip).
    let fillsHeight: Bool
    let onSettle: (ID) -> Void
    let page: (ID) -> Page

    init(
        pages: [ID], position: Binding<ID?>, fillsHeight: Bool = true, onSettle: @escaping (ID) -> Void = { _ in },
        @ViewBuilder page: @escaping (ID) -> Page
    ) {
        self.pages = pages
        _position = position
        self.fillsHeight = fillsHeight
        self.onSettle = onSettle
        self.page = page
    }

    /// Whether a swipe is under way; a change of size re-centres the page only while nothing moves.
    @State private var isScrolling = false

    var body: some View {
        ScrollViewReader { proxy in
            scroller
                // A change of the space it is given (a menu or a popover over the screen on the iPhone SE) left the
                // lazy stack on a page a year away, without a scroll to report it: the page shown is set again.
                .onGeometryChange(for: CGSize.self, of: { $0.size }, action: { _, _ in
                    guard !isScrolling, let position else { return }
                    proxy.scrollTo(position, anchor: .center)
                })
        }
    }

    private var scroller: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(pages, id: \.self) { id in
                    page(id)
                        .containerRelativeFrame(fillsHeight ? [.horizontal, .vertical] : .horizontal)
                        // Only the page shown is read: VoiceOver never wanders into a neighbour drawn off screen (it
                        // turns pages with the scroll view's three-finger swipe, or the screen's own actions).
                        .accessibilityHidden(id != position)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $position, anchor: .center)
        .scrollIndicators(.hidden)
        .onScrollPhaseChange { _, phase in
            isScrolling = phase != .idle
            guard phase == .idle, let position else { return }
            onSettle(position)
        }
        .fixedSize(horizontal: false, vertical: !fillsHeight)
    }
}
