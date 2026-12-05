//
//  StaggeredStack.swift
//  BelloHub
//

import SwiftUI

/// A vertical stack whose children arrive one after another. It assigns the stagger index to each
/// top-level child so no screen edits its blocks by hand. Only the screen's arrival rises: a block that shows up after
/// `Motion.arrivalWindow` (another tab of the record, a notice, the content after its skeleton) is simply there, and
/// the screen's own transition, if any, speaks for it.
///
/// It takes the whole width it is offered. A screen puts it in a scroll view, and a scroll view whose content is
/// narrower than the screen shrank to that content: the import result with nothing under its title came out as a
/// column in the middle, its text off the gutter and the sheet's grey down both sides (SHEET-1, 2026-11-29).
struct StaggeredStack<Content: View>: View {
    var alignment: HorizontalAlignment = .leading
    var spacing: CGFloat = Spacing.section
    @ViewBuilder var content: Content
    @State private var hasArrived = false

    var body: some View {
        VStack(alignment: alignment, spacing: spacing) {
            Group(subviews: content) { subviews in
                ForEach(Array(subviews.enumerated()), id: \.element.id) { index, subview in
                    subview.motionArrival(index: index, isArriving: !hasArrived)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
        .task {
            try? await Task.sleep(for: .seconds(Motion.arrivalWindow))
            hasArrived = true
        }
    }
}
