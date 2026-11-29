//
//  CalendarPager.swift
//  BelloHub
//

import SwiftUI

/// The days (or weeks) of the Calendar tab side by side: a swipe carries the next one in under the finger and, once it
/// has come to rest, makes it the one shown (D118, docs/09-MOTION.md section 3.10). Built again on every other change
/// (a day chosen, Today, the month calendar, a deep link, Day or Week), with its own position, so the old pager keeps
/// its page while the two crossfade.
struct CalendarPager<Page: View>: View {
    let viewModel: CalendarViewModel
    let page: (Date) -> Page

    @State private var position: Date?

    init(viewModel: CalendarViewModel, @ViewBuilder page: @escaping (Date) -> Page) {
        self.viewModel = viewModel
        self.page = page
        _position = State(initialValue: viewModel.selectedPage)
    }

    var body: some View {
        PagedScroller(pages: viewModel.pages, position: $position, onSettle: settle, page: page)
            .onChange(of: viewModel.selectedPage) { _, selected in
                if position != selected { position = selected }
            }
    }

    private func settle(_ page: Date) {
        guard page != viewModel.selectedPage else { return }
        viewModel.showPage(page)
    }
}
