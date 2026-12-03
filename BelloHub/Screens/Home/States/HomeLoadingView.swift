//
//  HomeLoadingView.swift
//  BelloHub
//

import SwiftUI

/// Home while the day is read: the new shape in grey, with the round actions already there to use.
struct HomeLoadingView<Actions: View>: View {
    @ViewBuilder let actions: Actions

    private static var cardHeight: CGFloat { 190 }
    private static var lineHeight: CGFloat { 64 }

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // One element, so VoiceOver does not walk empty rectangles.
            Skeleton(height: Self.cardHeight, cornerRadius: Radius.hero)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("scheduling.loading"))
                .accessibilityIdentifier("home.loading")
            actions
            VStack(spacing: Spacing.row) {
                ForEach(0..<2, id: \.self) { _ in
                    Skeleton(height: Self.lineHeight, cornerRadius: Radius.card)
                }
            }
            .accessibilityHidden(true)
        }
    }
}
