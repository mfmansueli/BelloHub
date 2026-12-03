//
//  HomeLoadingView.swift
//  BelloHub
//

import SwiftUI

/// Home while the day is read: the new shape in grey, with the round actions already there to use.
struct HomeLoadingView<Actions: View>: View {
    @ViewBuilder let actions: Actions

    /// When, the time and who: the card's three parts.
    private static var whenSize: CGSize { CGSize(width: 164, height: 26) }
    private static var timeSize: CGSize { CGSize(width: 136, height: 58) }
    private static var whoHeight: CGFloat { 70 }
    private static var lineHeight: CGFloat { 56 }

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // One element, so VoiceOver does not walk empty rectangles.
            VStack(alignment: .leading, spacing: Spacing.row) {
                Skeleton(height: Self.whenSize.height).frame(width: Self.whenSize.width)
                Skeleton(height: Self.timeSize.height).frame(width: Self.timeSize.width)
                Skeleton(height: Self.whoHeight, cornerRadius: Radius.card)
            }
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
