//
//  View+CardEndTextButtons.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// For a row of `.belloTertiary` buttons that ends a card: their words sit centered in a 56 pt glove target, so
    /// the empty half of the target below the words added to the card's own inset and the card looked taller below its
    /// last words than above its first (Home's held clients card, w5-waiting review). The row gives that empty part
    /// back; the targets keep their size and reach into the card's inset.
    func textButtonsAtCardEnd() -> some View {
        modifier(CardEndTextButtons())
    }
}

private struct CardEndTextButtons: ViewModifier {
    /// One line of `Typography.calloutStrong` (16 pt DM Sans), scaled with the text size.
    @ScaledMetric(relativeTo: .callout) private var lineHeight: CGFloat = 21

    func body(content: Content) -> some View {
        content.padding(.bottom, -max(0, (Spacing.gloveTarget - lineHeight) / 2))
    }
}
