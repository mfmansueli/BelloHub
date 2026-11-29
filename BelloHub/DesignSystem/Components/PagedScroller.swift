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
    /// How many times the page at rest was put right, so a scroll view that cannot get there is not asked forever.
    @State private var corrections = 0
    /// True once the page asked for has been seen at rest: from then on only a swipe moves the pages.
    @State private var hasShownPosition = false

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
            guard phase == .idle, let position else { return }
            onSettle(position)
        }
        // When it first appears, the lazy stack now and then came to rest a year away from `position` (skeleton
        // pages under a loaded day, about one launch in eight on the iPhone SE), with no scroll to report it. Until
        // the page asked for has been seen, a page at rest that is not it gets the position again, and the scroll
        // view goes there. Only until then: a correction later on (a long press lifting a visit into its menu
        // changes what is visible) cancelled the menu and opened the visit instead. Not through a ScrollViewReader:
        // with one around this scroll view the toolbar's ⋯ menu stopped answering a tap on its rows.
        .onScrollTargetVisibilityChange(idType: ID.self, threshold: 0.5) { shown in
            guard !hasShownPosition, let wanted = position, !shown.isEmpty else { return }
            if shown.contains(wanted) {
                hasShownPosition = true
                return
            }
            guard !isScrolling, corrections < 3 else { return }
            corrections += 1
            position = nil
            Task { position = wanted }
        }
        // New pages (the calendar cuts its days again once her business time zone is read, after the first frame
        // with the iPhone's zone: TZ=Pacific/Honolulu, 2026-11-29) keep the scroll offset, which is now another
        // page, often a skeleton a year away: the page asked for must be seen at rest again.
        .onChange(of: pages) { _, _ in
            hasShownPosition = false
            corrections = 0
        }
        .fixedSize(horizontal: false, vertical: !fillsHeight)
    }
}
