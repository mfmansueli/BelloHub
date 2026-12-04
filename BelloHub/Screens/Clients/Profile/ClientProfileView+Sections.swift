//
//  ClientProfileView+Sections.swift
//  BelloHub
//

import SwiftUI

// MARK: - The four tabs, in the page and pinned in the thin bar

extension ClientProfileView {
    /// The page's height and its insets, read together so the pinned copy is left out of both.
    struct PageFrame: Equatable {
        let height: CGFloat
        let top: CGFloat
        let bottom: CGFloat
    }

    /// The tabs in the page. Parked a little below the bar, clear of its edge; the padding is taken back outside.
    var pageSections: some View {
        ClientRecordSectionPicker(selection: $viewModel.section)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .scrollView).minY } action: { top in
                sectionsTop = top
                updatePin()
            }
            // The copy in the bar stands in its place: one switcher for VoiceOver and the tests.
            .opacity(areSectionsPinned ? 0 : 1)
            .accessibilityHidden(areSectionsPinned)
            .padding(.top, Spacing.sm)
            .id(Self.sectionsID)
            .padding(.top, -Spacing.sm)
    }

    /// The copy in the thin bar once the tabs in the page went under it (`RecordSectionsPin`).
    @ViewBuilder
    var barSections: some View {
        if areSectionsPinned {
            ClientRecordSectionPicker(selection: $viewModel.section)
                .padding(.horizontal, Spacing.gutter)
                .padding(.bottom, Spacing.sm)
        }
    }

    /// Pinned, the tabs stay in the bar and the chosen section starts under them; in the page, the tabs go up to the
    /// bar. Scrolling the tabs in the page to the top while pinned would park them under the copy, then unpin it.
    func showSections(_ proxy: ScrollViewProxy) {
        let target = areSectionsPinned ? Self.sectionStartID : Self.sectionsID
        withAnimation(reduceMotion ? nil : Motion.ease(Motion.Duration.fade)) {
            proxy.scrollTo(target, anchor: .top)
        }
    }

    func measure(_ frame: PageFrame) {
        barBottom = RecordSectionsPin.barBottom(topInset: frame.top, current: barBottom, isPinned: areSectionsPinned)
        // Without the pinned copy: its height would shorten the section, the page would scroll back and unpin it.
        let height = frame.height - barBottom - frame.bottom
        sectionHeight = max(0, height - Spacing.touchTarget - Spacing.md - Spacing.sm)
        updatePin()
    }

    private func updatePin() {
        let pinned = RecordSectionsPin.isPinned(sectionsTop: sectionsTop, barBottom: barBottom)
        if pinned != areSectionsPinned { areSectionsPinned = pinned }
    }
}
