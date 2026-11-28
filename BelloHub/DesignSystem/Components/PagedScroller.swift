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

    /// Whether a swipe (or a glide to a page) is under way: the page at rest is put right only while nothing moves.
    @State private var isScrolling = false
    /// How many times in a row the page at rest was put right, so a scroll view that cannot get there is not asked
    /// forever.
    @State private var corrections = 0

    var body: some View {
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
            if isScrolling { corrections = 0 }
            guard phase == .idle, let position else { return }
            onSettle(position)
        }
        // At launch the lazy stack now and then came to rest a year away from `position` (skeleton pages under a
        // loaded day, about one launch in eight on the iPhone SE), with no scroll to report it. When the page at rest
        // is not the one asked for, the position is given again, and the scroll view goes there. Not through a
        // ScrollViewReader: with one around this scroll view the toolbar's ⋯ menu stopped answering a tap on its rows.
        .onScrollTargetVisibilityChange(idType: ID.self, threshold: 0.5) { shown in
            guard !isScrolling, corrections < 3, let wanted = position, !shown.isEmpty, !shown.contains(wanted)
            else { return }
            corrections += 1
            position = nil
            Task { position = wanted }
        }
        .fixedSize(horizontal: false, vertical: !fillsHeight)
    }
}
